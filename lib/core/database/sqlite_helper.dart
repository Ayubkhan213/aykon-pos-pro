import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/db_constants.dart';

// ════════════════════════════════════════════════════════════════
//  SqliteHelper  — singleton, handles init / migrations / export
// ════════════════════════════════════════════════════════════════
class SqliteHelper {
  SqliteHelper._internal();
  static final SqliteHelper instance = SqliteHelper._internal();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // ── init ────────────────────────────────────────────────────
  Future<Database> _initDatabase() async {
    // Windows / Linux / macOS desktop — use FFI
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dir = await getApplicationSupportDirectory();
    final dbFolder = Directory('${dir.path}${Platform.pathSeparator}db');
    if (!await dbFolder.exists()) {
      await dbFolder.create(recursive: true);
    }
    final path = join(dbFolder.path, DbConstants.dbName);
    print('DB PATH: $path');

    return await openDatabase(
      path,
      version: DbConstants.dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        // Use rawQuery for PRAGMAs that return a value to avoid Android exceptions
        await db.rawQuery('PRAGMA journal_mode = WAL');
        await db.rawQuery('PRAGMA synchronous = NORMAL');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // ════════════════════════════════════════════════════════════
  //  CREATE  (fresh install — all tables in dependency order)
  // ════════════════════════════════════════════════════════════
  Future<void> _onCreate(Database db, int version) async {
    await db.transaction((txn) async {
      // ── 1. users ──────────────────────────────────────────
      await txn.execute('''
        CREATE TABLE ${DbConstants.usersTable} (
          ${DbConstants.id}                TEXT PRIMARY KEY,
          ${DbConstants.email}             TEXT UNIQUE NOT NULL,
          ${DbConstants.displayName}       TEXT,
          ${DbConstants.avatarPath}        TEXT,
          ${DbConstants.passwordHash}      TEXT NOT NULL,
          ${DbConstants.pinHash}           TEXT,
          ${DbConstants.pinAttempts}       INTEGER DEFAULT 0,
          ${DbConstants.pinLockedUntil}    TEXT,
          ${DbConstants.isBiometricEnabled} INTEGER DEFAULT 0,
          ${DbConstants.biometricEnabledAt} TEXT,
          ${DbConstants.isEmailVerified}   INTEGER DEFAULT 0,
          ${DbConstants.isLoggedIn}        INTEGER DEFAULT 0,
          ${DbConstants.lastLoginAt}       TEXT,
          ${DbConstants.securityQuestion1} TEXT,
          ${DbConstants.securityAnswer1}   TEXT,
          ${DbConstants.securityQuestion2} TEXT,
          ${DbConstants.securityAnswer2}   TEXT,
          ${DbConstants.securityKey}       TEXT,
          ${DbConstants.createdAt}         TEXT NOT NULL,
          ${DbConstants.updatedAt}         TEXT NOT NULL
        )
      ''');

      // ── 2. sessions  (auto-login control) ─────────────────
      // One active row per device. On app open: check token +
      // expires_at → skip login screen if valid.
      await txn.execute('''
        CREATE TABLE ${DbConstants.sessionsTable} (
          ${DbConstants.id}            INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.userId}        TEXT NOT NULL,
          ${DbConstants.sessionToken}  TEXT UNIQUE NOT NULL,
          ${DbConstants.deviceInfo}    TEXT,
          ${DbConstants.lastActiveAt}  TEXT NOT NULL,
          ${DbConstants.expiresAt}     TEXT NOT NULL,
          ${DbConstants.createdAt}     TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.userId})
            REFERENCES ${DbConstants.usersTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_session_user ON ${DbConstants.sessionsTable}(${DbConstants.userId})',
      );
      await txn.execute(
        'CREATE INDEX idx_session_token ON ${DbConstants.sessionsTable}(${DbConstants.sessionToken})',
      );

      // ── 3. business_profiles ──────────────────────────────
      // type drives UI behaviour:
      //   'carpet'   → area calculator, sqft/sqm unit, transport cost, price tiers
      //   'shoes'    → product variants (sizes), unit qty
      //   'books'    → barcode scanning, ISBN, unit qty
      //   'pharmacy' → expiry dates mandatory, batch tracking
      //   'clothing' → variants (size + colour)
      //   'general'  → simple unit qty, no special mode
      await txn.execute('''
        CREATE TABLE ${DbConstants.businessProfilesTable} (
          ${DbConstants.id}                 TEXT PRIMARY KEY,
          ${DbConstants.userId}             TEXT NOT NULL,
          ${DbConstants.name}               TEXT NOT NULL,
          ${DbConstants.type}               TEXT NOT NULL DEFAULT 'general',
          ${DbConstants.phone}              TEXT,
          ${DbConstants.address}            TEXT,
          ${DbConstants.logoPath}           TEXT,
          ${DbConstants.currency}           TEXT DEFAULT 'PKR',
          ${DbConstants.taxNumber}          TEXT,
          ${DbConstants.defaultUnitType}    TEXT DEFAULT 'unit',
          ${DbConstants.wastePercentage}    REAL DEFAULT 5.0,
          ${DbConstants.hasAreaCalculator}  INTEGER DEFAULT 0,
          ${DbConstants.isActive}           INTEGER DEFAULT 1,
          ${DbConstants.createdAt}          TEXT NOT NULL,
          ${DbConstants.updatedAt}          TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.userId})
            REFERENCES ${DbConstants.usersTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');

      // ── 4. tax_settings ───────────────────────────────────
      await txn.execute('''
        CREATE TABLE ${DbConstants.taxSettingsTable} (
          ${DbConstants.id}          INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.businessId}  TEXT NOT NULL UNIQUE,
          ${DbConstants.isEnabled}   INTEGER DEFAULT 0,
          ${DbConstants.taxName}     TEXT DEFAULT 'GST',
          ${DbConstants.taxRate}     REAL DEFAULT 0.0,
          ${DbConstants.createdAt}   TEXT NOT NULL,
          ${DbConstants.updatedAt}   TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.businessId})
            REFERENCES ${DbConstants.businessProfilesTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');

      // ── 5. receipt_settings ───────────────────────────────
      await txn.execute('''
        CREATE TABLE ${DbConstants.receiptSettingsTable} (
          ${DbConstants.id}          INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.businessId}  TEXT NOT NULL UNIQUE,
          ${DbConstants.footerText}  TEXT,
          ${DbConstants.showLogo}    INTEGER DEFAULT 1,
          ${DbConstants.showAddress} INTEGER DEFAULT 1,
          ${DbConstants.showPhone}   INTEGER DEFAULT 1,
          ${DbConstants.showTax}     INTEGER DEFAULT 1,
          ${DbConstants.showBarcode} INTEGER DEFAULT 0,
          ${DbConstants.paperSize}   TEXT DEFAULT '80mm',
          ${DbConstants.createdAt}   TEXT NOT NULL,
          ${DbConstants.updatedAt}   TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.businessId})
            REFERENCES ${DbConstants.businessProfilesTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');

      // ── 6. categories ─────────────────────────────────────
      await txn.execute('''
        CREATE TABLE ${DbConstants.categoryTable} (
          ${DbConstants.id}           INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.businessId}   TEXT NOT NULL,
          ${DbConstants.categoryName} TEXT NOT NULL COLLATE NOCASE,
          ${DbConstants.description}  TEXT,
          ${DbConstants.colorHex}     TEXT DEFAULT '#534AB7',
          ${DbConstants.unitOverride} TEXT,
          ${DbConstants.isActive}     INTEGER DEFAULT 1,
          ${DbConstants.createdAt}    TEXT NOT NULL,
          ${DbConstants.updatedAt}    TEXT NOT NULL,
          UNIQUE(${DbConstants.businessId}, ${DbConstants.categoryName}),
          FOREIGN KEY (${DbConstants.businessId})
            REFERENCES ${DbConstants.businessProfilesTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');

      // ── 7. suppliers ──────────────────────────────────────
      await txn.execute('''
        CREATE TABLE ${DbConstants.suppliersTable} (
          ${DbConstants.id}                  INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.businessId}          TEXT NOT NULL,
          ${DbConstants.supplierName}        TEXT NOT NULL COLLATE NOCASE,
          ${DbConstants.supplierPhone}       TEXT,
          ${DbConstants.supplierEmail}       TEXT,
          ${DbConstants.supplierAddress}     TEXT,
          ${DbConstants.supplierCompanyName} TEXT,
          ${DbConstants.notes}               TEXT,
          ${DbConstants.isActive}            INTEGER DEFAULT 1,
          ${DbConstants.createdAt}           TEXT NOT NULL,
          ${DbConstants.updatedAt}           TEXT NOT NULL,
          UNIQUE(${DbConstants.businessId}, ${DbConstants.supplierName}),
          FOREIGN KEY (${DbConstants.businessId})
            REFERENCES ${DbConstants.businessProfilesTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');


      // ── 10. products ──────────────────────────────────────
      // Works for ALL business types:
      //   carpet  → unit_type='sqft', min/max sale price per sqft
      //   books   → unit_type='unit', barcode=ISBN
      //   shoes   → unit_type='unit', has_variants=1
      //   general → unit_type='unit'
      await txn.execute('''
        CREATE TABLE ${DbConstants.productsTable} (
          ${DbConstants.id}               INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.businessId}       TEXT NOT NULL,
          ${DbConstants.categoryId}       INTEGER,
          ${DbConstants.productName}      TEXT NOT NULL COLLATE NOCASE,
          ${DbConstants.barcode}          TEXT,
          ${DbConstants.sku}              TEXT,
          ${DbConstants.unitType}         TEXT NOT NULL DEFAULT 'unit',
          ${DbConstants.defaultSalePrice} REAL NOT NULL DEFAULT 0.0,
          ${DbConstants.minSalePrice}     REAL DEFAULT 0.0,
          ${DbConstants.maxSalePrice}     REAL DEFAULT 0.0,
          ${DbConstants.currentStock}     REAL DEFAULT 0.0,
          ${DbConstants.lowStockAlert}    REAL DEFAULT 5.0,
          ${DbConstants.imagePath}        TEXT,
          ${DbConstants.availableForSale} INTEGER DEFAULT 1,
          ${DbConstants.hasVariants}      INTEGER DEFAULT 0,
          ${DbConstants.carpetWidth}      REAL,
          ${DbConstants.minProfit}        REAL DEFAULT 0.0,
          ${DbConstants.maxProfit}        REAL DEFAULT 0.0,
          ${DbConstants.description}      TEXT,
          ${DbConstants.notes}            TEXT,
          ${DbConstants.isActive}         INTEGER DEFAULT 1,
          ${DbConstants.createdAt}        TEXT NOT NULL,
          ${DbConstants.updatedAt}        TEXT NOT NULL,
          UNIQUE(${DbConstants.businessId}, ${DbConstants.productName}),
          FOREIGN KEY (${DbConstants.businessId})
            REFERENCES ${DbConstants.businessProfilesTable}(${DbConstants.id})
            ON DELETE CASCADE,
          FOREIGN KEY (${DbConstants.categoryId})
            REFERENCES ${DbConstants.categoryTable}(${DbConstants.id})
            ON DELETE SET NULL
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_product_barcode ON ${DbConstants.productsTable}(${DbConstants.barcode})',
      );
      await txn.execute(
        'CREATE INDEX idx_product_sku ON ${DbConstants.productsTable}(${DbConstants.sku})',
      );
      await txn.execute(
        'CREATE INDEX idx_product_category ON ${DbConstants.productsTable}(${DbConstants.categoryId})',
      );

      // ── 11. product_variants  (sizes, colours, editions) ──
      // Shoes: variant_name='Size 42', 'Size 43'
      // Books: variant_name='Hardcover', 'Paperback'
      // Clothing: variant_name='Red-M', 'Blue-L'
      await txn.execute('''
        CREATE TABLE ${DbConstants.productVariantsTable} (
          ${DbConstants.id}             INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.productId}      INTEGER NOT NULL,
          ${DbConstants.variantName}    TEXT NOT NULL,
          ${DbConstants.variantSku}     TEXT,
          ${DbConstants.variantBarcode} TEXT,
          ${DbConstants.variantStock}   REAL DEFAULT 0.0,
          ${DbConstants.variantPrice}   REAL,
          ${DbConstants.variantImage}   TEXT,
          ${DbConstants.isActive}       INTEGER DEFAULT 1,
          ${DbConstants.createdAt}      TEXT NOT NULL,
          ${DbConstants.updatedAt}      TEXT NOT NULL,
          UNIQUE(${DbConstants.productId}, ${DbConstants.variantName}),
          FOREIGN KEY (${DbConstants.productId})
            REFERENCES ${DbConstants.productsTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_variant_barcode ON ${DbConstants.productVariantsTable}(${DbConstants.variantBarcode})',
      );

      // ── 12. inventory_batches  (one row per stock-in event) ─
      // Each purchase/delivery creates a new batch.
      // Carpet: qty in sqft, transport spread per unit
      // Books:  qty in units, cost per book
      await txn.execute('''
        CREATE TABLE ${DbConstants.inventoryBatchTable} (
          ${DbConstants.id}                  INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.productId}           INTEGER NOT NULL,
          ${DbConstants.variantId}           INTEGER,
          ${DbConstants.supplierId}          INTEGER,
          ${DbConstants.batchNumber}         TEXT,
          ${DbConstants.barcode}             TEXT,
          ${DbConstants.initialQty}          REAL NOT NULL,
          ${DbConstants.currentQty}          REAL NOT NULL,
          ${DbConstants.expiryDate}          TEXT,
          ${DbConstants.costPrice}           REAL NOT NULL DEFAULT 0.0,
          ${DbConstants.transportCostTotal}  REAL DEFAULT 0.0,
          ${DbConstants.transportCostPerUnit} REAL DEFAULT 0.0,
          ${DbConstants.trueCostPerUnit}     REAL NOT NULL DEFAULT 0.0,
          ${DbConstants.batchMinSalePrice}   REAL DEFAULT 0.0,
          ${DbConstants.batchMaxSalePrice}   REAL DEFAULT 0.0,
          ${DbConstants.notes}               TEXT,
          ${DbConstants.createdAt}           TEXT NOT NULL,
          ${DbConstants.updatedAt}           TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.productId})
            REFERENCES ${DbConstants.productsTable}(${DbConstants.id})
            ON DELETE CASCADE,
          FOREIGN KEY (${DbConstants.variantId})
            REFERENCES ${DbConstants.productVariantsTable}(${DbConstants.id})
            ON DELETE SET NULL,
          FOREIGN KEY (${DbConstants.supplierId})
            REFERENCES ${DbConstants.suppliersTable}(${DbConstants.id})
            ON DELETE SET NULL
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_batch_product ON ${DbConstants.inventoryBatchTable}(${DbConstants.productId})',
      );
      await txn.execute(
        'CREATE INDEX idx_batch_expiry ON ${DbConstants.inventoryBatchTable}(${DbConstants.expiryDate})',
      );
      await txn.execute(
        'CREATE INDEX idx_batch_supplier ON ${DbConstants.inventoryBatchTable}(${DbConstants.supplierId})',
      );

      // ── 13. stock_entries  (full ledger of every qty change) ─
      // stock_type:
      //   IN          — purchase/delivery
      //   OUT         — sold (linked to order)
      //   RETURN      — customer returned, stock restored
      //   ADJUSTMENT  — manual correction
      await txn.execute('''
        CREATE TABLE ${DbConstants.stockEntriesTable} (
          ${DbConstants.id}               INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.productId}        INTEGER NOT NULL,
          ${DbConstants.batchId}          INTEGER,
          ${DbConstants.variantId}        INTEGER,
          ${DbConstants.supplierId}       INTEGER,
          ${DbConstants.stockType}        TEXT NOT NULL
            CHECK(${DbConstants.stockType} IN ('IN','OUT','RETURN','ADJUSTMENT')),
          ${DbConstants.stockQuantity}    REAL NOT NULL,
          ${DbConstants.stockCostPrice}   REAL,
          ${DbConstants.stockSellingPrice} REAL,
          ${DbConstants.stockReferenceId}   TEXT,
          ${DbConstants.stockReferenceType} TEXT,
          ${DbConstants.performedBy}      TEXT,
          ${DbConstants.notes}            TEXT,
          ${DbConstants.createdAt}        TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.productId})
            REFERENCES ${DbConstants.productsTable}(${DbConstants.id})
            ON DELETE CASCADE,
          FOREIGN KEY (${DbConstants.batchId})
            REFERENCES ${DbConstants.inventoryBatchTable}(${DbConstants.id})
            ON DELETE SET NULL,
          FOREIGN KEY (${DbConstants.variantId})
            REFERENCES ${DbConstants.productVariantsTable}(${DbConstants.id})
            ON DELETE SET NULL,
          FOREIGN KEY (${DbConstants.supplierId})
            REFERENCES ${DbConstants.suppliersTable}(${DbConstants.id})
            ON DELETE SET NULL,
          FOREIGN KEY (${DbConstants.performedBy})
            REFERENCES ${DbConstants.usersTable}(${DbConstants.id})
            ON DELETE SET NULL
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_se_product ON ${DbConstants.stockEntriesTable}(${DbConstants.productId})',
      );
      await txn.execute(
        'CREATE INDEX idx_se_batch ON ${DbConstants.stockEntriesTable}(${DbConstants.batchId})',
      );
      await txn.execute(
        'CREATE INDEX idx_se_type ON ${DbConstants.stockEntriesTable}(${DbConstants.stockType})',
      );
      await txn.execute(
        'CREATE INDEX idx_se_ref ON ${DbConstants.stockEntriesTable}(${DbConstants.stockReferenceId})',
      );

      // ── 14. inventory_transactions  (audit trail) ─────────
      await txn.execute('''
        CREATE TABLE ${DbConstants.inventoryTransactionTable} (
          ${DbConstants.id}            INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.batchId}       INTEGER NOT NULL,
          ${DbConstants.productId}     INTEGER NOT NULL,
          ${DbConstants.variantId}     INTEGER,
          ${DbConstants.txnType}       TEXT NOT NULL,
          ${DbConstants.qtyChange}     REAL NOT NULL,
          ${DbConstants.referenceId}   TEXT,
          ${DbConstants.referenceType} TEXT,
          ${DbConstants.performedBy}   TEXT,
          ${DbConstants.notes}         TEXT,
          ${DbConstants.createdAt}     TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.batchId})
            REFERENCES ${DbConstants.inventoryBatchTable}(${DbConstants.id})
            ON DELETE CASCADE,
          FOREIGN KEY (${DbConstants.productId})
            REFERENCES ${DbConstants.productsTable}(${DbConstants.id})
            ON DELETE CASCADE,
          FOREIGN KEY (${DbConstants.performedBy})
            REFERENCES ${DbConstants.usersTable}(${DbConstants.id})
            ON DELETE SET NULL
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_txn_batch ON ${DbConstants.inventoryTransactionTable}(${DbConstants.batchId})',
      );
      await txn.execute(
        'CREATE INDEX idx_txn_product ON ${DbConstants.inventoryTransactionTable}(${DbConstants.productId})',
      );

      // ── 15. customers ─────────────────────────────────────
      await txn.execute('''
        CREATE TABLE ${DbConstants.customersTable} (
          ${DbConstants.id}              INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.businessId}      TEXT NOT NULL,
          ${DbConstants.customerName}    TEXT NOT NULL COLLATE NOCASE,
          ${DbConstants.customerPhone}   TEXT,
          ${DbConstants.customerAddress} TEXT,
          ${DbConstants.notes}           TEXT,
          ${DbConstants.totalSpent}      REAL DEFAULT 0.0,
          ${DbConstants.totalOrders}     INTEGER DEFAULT 0,
          ${DbConstants.isActive}        INTEGER DEFAULT 1,
          ${DbConstants.createdAt}       TEXT NOT NULL,
          ${DbConstants.updatedAt}       TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.businessId})
            REFERENCES ${DbConstants.businessProfilesTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_customer_phone ON ${DbConstants.customersTable}(${DbConstants.customerPhone})',
      );

      // ── 16. orders ────────────────────────────────────────
      // order_type: 'sale' | 'return'
      // For returns: original_order_id links back to the sale.
      // order_status: 'completed' | 'partial' | 'returned' | 'voided'
      await txn.execute('''
        CREATE TABLE ${DbConstants.ordersTable} (
          ${DbConstants.id}              INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.businessId}      TEXT NOT NULL,
          ${DbConstants.customerId}      INTEGER,
          ${DbConstants.orderNumber}     TEXT UNIQUE NOT NULL,
          ${DbConstants.orderType}       TEXT NOT NULL DEFAULT 'sale',
          ${DbConstants.originalOrderId} INTEGER,
          ${DbConstants.subtotal}        REAL NOT NULL DEFAULT 0.0,
          ${DbConstants.taxAmount}       REAL DEFAULT 0.0,
          ${DbConstants.discountAmount}  REAL DEFAULT 0.0,
          ${DbConstants.transportCharge} REAL DEFAULT 0.0,
          ${DbConstants.totalAmount}     REAL NOT NULL DEFAULT 0.0,
          ${DbConstants.paidAmount}      REAL DEFAULT 0.0,
          ${DbConstants.outstanding}     REAL DEFAULT 0.0,
          ${DbConstants.orderStatus}     TEXT NOT NULL DEFAULT 'completed',
          ${DbConstants.notes}           TEXT,
          ${DbConstants.saleDate}        TEXT NOT NULL,
          ${DbConstants.createdAt}       TEXT NOT NULL,
          ${DbConstants.updatedAt}       TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.businessId})
            REFERENCES ${DbConstants.businessProfilesTable}(${DbConstants.id})
            ON DELETE CASCADE,
          FOREIGN KEY (${DbConstants.customerId})
            REFERENCES ${DbConstants.customersTable}(${DbConstants.id})
            ON DELETE SET NULL,
          FOREIGN KEY (${DbConstants.originalOrderId})
            REFERENCES ${DbConstants.ordersTable}(${DbConstants.id})
            ON DELETE SET NULL
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_order_business ON ${DbConstants.ordersTable}(${DbConstants.businessId})',
      );
      await txn.execute(
        'CREATE INDEX idx_order_customer ON ${DbConstants.ordersTable}(${DbConstants.customerId})',
      );
      await txn.execute(
        'CREATE INDEX idx_order_date ON ${DbConstants.ordersTable}(${DbConstants.saleDate})',
      );
      await txn.execute(
        'CREATE INDEX idx_order_type ON ${DbConstants.ordersTable}(${DbConstants.orderType})',
      );

      // ── 17. order_items ───────────────────────────────────
      // quantity  → REAL so carpet sqft works (e.g. 162.75 sqft)
      // room_dimensions → JSON string for carpet multi-room:
      //   [{"label":"Living room","length":4.5,"width":3.2},
      //    {"label":"Hallway","length":2.0,"width":1.5}]
      // cost_price_snapshot → locked-in cost at time of sale
      // line_profit = (unit_price - cost_price_snapshot) * quantity
      await txn.execute('''
        CREATE TABLE ${DbConstants.orderItemsTable} (
          ${DbConstants.id}                 TEXT PRIMARY KEY,
          ${DbConstants.orderId}            INTEGER NOT NULL,
          ${DbConstants.itemId}             INTEGER NOT NULL,
          ${DbConstants.variantId}          INTEGER,
          ${DbConstants.batchId}            INTEGER,
          ${DbConstants.quantity}           REAL NOT NULL,
          ${DbConstants.unitPrice}          REAL NOT NULL,
          ${DbConstants.costPriceSnapshot}  REAL NOT NULL DEFAULT 0.0,
          ${DbConstants.lineTotal}          REAL NOT NULL,
          ${DbConstants.lineProfit}         REAL NOT NULL DEFAULT 0.0,
          ${DbConstants.roomDimensions}     TEXT,
          ${DbConstants.wasteQty}           REAL DEFAULT 0.0,
          ${DbConstants.isReturned}         INTEGER DEFAULT 0,
          ${DbConstants.returnedQty}        REAL DEFAULT 0.0,
          ${DbConstants.createdAt}          TEXT NOT NULL,
          ${DbConstants.updatedAt}          TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.orderId})
            REFERENCES ${DbConstants.ordersTable}(${DbConstants.id})
            ON DELETE CASCADE,
          FOREIGN KEY (${DbConstants.itemId})
            REFERENCES ${DbConstants.productsTable}(${DbConstants.id}),
          FOREIGN KEY (${DbConstants.variantId})
            REFERENCES ${DbConstants.productVariantsTable}(${DbConstants.id})
            ON DELETE SET NULL,
          FOREIGN KEY (${DbConstants.batchId})
            REFERENCES ${DbConstants.inventoryBatchTable}(${DbConstants.id})
            ON DELETE SET NULL
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_oi_order ON ${DbConstants.orderItemsTable}(${DbConstants.orderId})',
      );
      await txn.execute(
        'CREATE INDEX idx_oi_product ON ${DbConstants.orderItemsTable}(${DbConstants.itemId})',
      );


      // ── 19. order_payments ────────────────────────────────
      // Split payments supported: one order → multiple payment rows.
      await txn.execute('''
        CREATE TABLE ${DbConstants.orderPaymentsTable} (
          ${DbConstants.id}             INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.orderId}        INTEGER NOT NULL,
          ${DbConstants.paymentMethod}  TEXT NOT NULL DEFAULT 'cash',
          ${DbConstants.paymentStatus}  TEXT NOT NULL DEFAULT 'paid',
          ${DbConstants.paidAmountCol}  REAL NOT NULL,
          ${DbConstants.transactionRef} TEXT,
          ${DbConstants.paymentDate}    TEXT NOT NULL,
          ${DbConstants.createdAt}      TEXT NOT NULL,
          ${DbConstants.updatedAt}      TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.orderId})
            REFERENCES ${DbConstants.ordersTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_pay_order ON ${DbConstants.orderPaymentsTable}(${DbConstants.orderId})',
      );

      // ── 20. order_returns ─────────────────────────────────
      // One return record per return event. Linked to original order.
      // restock_items=1 → trigger stock_entries 'RETURN' rows.
      await txn.execute('''
        CREATE TABLE ${DbConstants.orderReturnsTable} (
          ${DbConstants.id}             INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.businessId}     TEXT NOT NULL,
          ${DbConstants.orderId}        INTEGER NOT NULL,
          ${DbConstants.returnReason}   TEXT,
          ${DbConstants.refundAmount}   REAL NOT NULL DEFAULT 0.0,
          ${DbConstants.refundMethod}   TEXT DEFAULT 'cash',
          ${DbConstants.restockItems}   INTEGER DEFAULT 1,
          ${DbConstants.returnedBy}     TEXT,
          ${DbConstants.notes}          TEXT,
          ${DbConstants.returnDate}     TEXT NOT NULL,
          ${DbConstants.createdAt}      TEXT NOT NULL,
          ${DbConstants.updatedAt}      TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.orderId})
            REFERENCES ${DbConstants.ordersTable}(${DbConstants.id})
            ON DELETE CASCADE,
          FOREIGN KEY (${DbConstants.businessId})
            REFERENCES ${DbConstants.businessProfilesTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_return_order ON ${DbConstants.orderReturnsTable}(${DbConstants.orderId})',
      );

      // ── 21. order_return_items ────────────────────────────
      // Line-level detail for each returned item.
      await txn.execute('''
        CREATE TABLE ${DbConstants.orderReturnItemsTable} (
          ${DbConstants.id}               INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.returnId}         INTEGER NOT NULL,
          ${DbConstants.orderItemId}      TEXT NOT NULL,
          ${DbConstants.productId}        INTEGER NOT NULL,
          ${DbConstants.variantId}        INTEGER,
          ${DbConstants.batchId}          INTEGER,
          ${DbConstants.returnQty}        REAL NOT NULL,
          ${DbConstants.returnUnitPrice}  REAL NOT NULL,
          ${DbConstants.returnLineTotal}  REAL NOT NULL,
          ${DbConstants.notes}            TEXT,
          ${DbConstants.createdAt}        TEXT NOT NULL,
          FOREIGN KEY (${DbConstants.returnId})
            REFERENCES ${DbConstants.orderReturnsTable}(${DbConstants.id})
            ON DELETE CASCADE,
          FOREIGN KEY (${DbConstants.orderItemId})
            REFERENCES ${DbConstants.orderItemsTable}(${DbConstants.id}),
          FOREIGN KEY (${DbConstants.productId})
            REFERENCES ${DbConstants.productsTable}(${DbConstants.id}),
          FOREIGN KEY (${DbConstants.variantId})
            REFERENCES ${DbConstants.productVariantsTable}(${DbConstants.id})
            ON DELETE SET NULL,
          FOREIGN KEY (${DbConstants.batchId})
            REFERENCES ${DbConstants.inventoryBatchTable}(${DbConstants.id})
            ON DELETE SET NULL
        )
      ''');

      // ── 22. analytics_cache ───────────────────────────────
      // Rebuilt after every sale/return. Dashboard reads here.
      // UNIQUE on (business_id + period_type + period_key) for upsert.
      await txn.execute('''
        CREATE TABLE ${DbConstants.analyticsCacheTable} (
          ${DbConstants.id}               INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.businessId}       TEXT NOT NULL,
          ${DbConstants.periodType}       TEXT NOT NULL,
          ${DbConstants.periodKey}        TEXT NOT NULL,
          ${DbConstants.totalRevenue}     REAL DEFAULT 0.0,
          ${DbConstants.totalCost}        REAL DEFAULT 0.0,
          ${DbConstants.totalProfit}      REAL DEFAULT 0.0,
          ${DbConstants.totalOrders}      INTEGER DEFAULT 0,
          ${DbConstants.totalSqftSold}    REAL DEFAULT 0.0,
          ${DbConstants.transportRevenue} REAL DEFAULT 0.0,
          ${DbConstants.totalReturns}     INTEGER DEFAULT 0,
          ${DbConstants.refundTotal}      REAL DEFAULT 0.0,
          ${DbConstants.updatedAt}        TEXT NOT NULL,
          UNIQUE(${DbConstants.businessId}, ${DbConstants.periodType}, ${DbConstants.periodKey}),
          FOREIGN KEY (${DbConstants.businessId})
            REFERENCES ${DbConstants.businessProfilesTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');
      await txn.execute(
        'CREATE INDEX idx_analytics_period ON ${DbConstants.analyticsCacheTable}(${DbConstants.businessId}, ${DbConstants.periodType}, ${DbConstants.periodKey})',
      );

      // ── 23. printers ──────────────────────────────────────
      await txn.execute('''
        CREATE TABLE ${DbConstants.printersTable} (
          ${DbConstants.id}            INTEGER PRIMARY KEY AUTOINCREMENT,
          ${DbConstants.businessId}    TEXT NOT NULL,
          ${DbConstants.printerType}   TEXT NOT NULL,
          ${DbConstants.name}          TEXT NOT NULL,
          ${DbConstants.printerUrl}    TEXT NOT NULL,
          ${DbConstants.printerLocation} TEXT,
          ${DbConstants.printerModel}  TEXT,
          ${DbConstants.isAvailable}   INTEGER DEFAULT 1,
          ${DbConstants.isDefault}     INTEGER DEFAULT 0,
          ${DbConstants.createdAt}     INTEGER NOT NULL,
          ${DbConstants.updatedAt}     INTEGER NOT NULL,
          FOREIGN KEY (${DbConstants.businessId})
            REFERENCES ${DbConstants.businessProfilesTable}(${DbConstants.id})
            ON DELETE CASCADE
        )
      ''');
    });
  }

  // ════════════════════════════════════════════════════════════
  //  UPGRADE  (add new columns/tables without breaking old data)
  // ════════════════════════════════════════════════════════════
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // 1. Add carpet_width to products table
      try {
        await db.execute(
          'ALTER TABLE ${DbConstants.productsTable} ADD COLUMN ${DbConstants.carpetWidth} REAL',
        );
      } catch (e) {
        print('Column carpet_width might already exist: $e');
      }

      // 2. Add variant_id to inventory_batches table if missing
      try {
        await db.execute(
          'ALTER TABLE ${DbConstants.inventoryBatchTable} ADD COLUMN ${DbConstants.variantId} INTEGER',
        );
      } catch (e) {
        print('Column variant_id might already exist: $e');
      }
    }

    if (oldVersion < 3) {
      // 3. Add min_profit and max_profit to products table
      try {
        await db.execute(
          'ALTER TABLE ${DbConstants.productsTable} ADD COLUMN ${DbConstants.minProfit} REAL DEFAULT 0.0',
        );
        await db.execute(
          'ALTER TABLE ${DbConstants.productsTable} ADD COLUMN ${DbConstants.maxProfit} REAL DEFAULT 0.0',
        );
      } catch (e) {
        print('Profit columns might already exist: $e');
      }
    }

    if (oldVersion < 4) {
      // 1. Create customers table
      try {
        await db.execute('''
          CREATE TABLE ${DbConstants.customersTable} (
            ${DbConstants.id}              INTEGER PRIMARY KEY AUTOINCREMENT,
            ${DbConstants.businessId}      TEXT NOT NULL,
            ${DbConstants.customerName}    TEXT NOT NULL COLLATE NOCASE,
            ${DbConstants.customerPhone}   TEXT,
            ${DbConstants.customerAddress} TEXT,
            ${DbConstants.notes}           TEXT,
            ${DbConstants.totalSpent}      REAL DEFAULT 0.0,
            ${DbConstants.totalOrders}     INTEGER DEFAULT 0,
            ${DbConstants.isActive}        INTEGER DEFAULT 1,
            ${DbConstants.createdAt}       TEXT NOT NULL,
            ${DbConstants.updatedAt}       TEXT NOT NULL,
            FOREIGN KEY (${DbConstants.businessId})
              REFERENCES ${DbConstants.businessProfilesTable}(${DbConstants.id})
              ON DELETE CASCADE
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_customer_phone ON ${DbConstants.customersTable}(${DbConstants.customerPhone})',
        );
      } catch (e) {
        print('Customers table might already exist: $e');
      }

      // 2. Add customerId column to orders table
      try {
        await db.execute(
          'ALTER TABLE ${DbConstants.ordersTable} ADD COLUMN ${DbConstants.customerId} INTEGER',
        );
      } catch (e) {
        print('Column customer_id might already exist: $e');
      }
    }
  }

  // ════════════════════════════════════════════════════════════
  //  HELPERS
  // ════════════════════════════════════════════════════════════

  /// Rebuild analytics cache for a given business + date string.
  /// Call this inside the same transaction after every sale/return save.
  Future<void> rebuildAnalyticsCache(
    DatabaseExecutor db, {
    required String businessId,
    required String dayKey, // 'YYYY-MM-DD'
    required String weekKey, // 'YYYY-WW'
    required String monthKey, // 'YYYY-MM'
  }) async {
    for (final period in [
      {'type': 'day', 'key': dayKey},
      {'type': 'week', 'key': weekKey},
      {'type': 'month', 'key': monthKey},
    ]) {
      final rows = await db.rawQuery(
        '''
        SELECT
          COALESCE(SUM(o.total_amount), 0)    AS revenue,
          COALESCE(SUM(oi.line_profit), 0)    AS profit,
          COALESCE(SUM(o.total_amount - oi_sum.cost), 0) AS cost,
          COUNT(DISTINCT o.id)                AS orders,
          COALESCE(SUM(
            CASE WHEN p.unit_type = 'sqft' THEN oi.quantity ELSE 0 END
          ), 0)                               AS sqft_sold,
          COALESCE(SUM(o.transport_charge), 0) AS transport,
          COALESCE(SUM(
            CASE WHEN o.order_type = 'return' THEN 1 ELSE 0 END
          ), 0)                               AS returns,
          COALESCE(SUM(
            CASE WHEN o.order_type = 'return' THEN o.total_amount ELSE 0 END
          ), 0)                               AS refunds
        FROM ${DbConstants.ordersTable} o
        JOIN ${DbConstants.orderItemsTable} oi ON oi.order_id = o.id
        JOIN ${DbConstants.productsTable} p ON p.id = oi.item_id
        LEFT JOIN (
          SELECT order_id,
            SUM(cost_price_snapshot * quantity) AS cost
          FROM ${DbConstants.orderItemsTable}
          GROUP BY order_id
        ) oi_sum ON oi_sum.order_id = o.id
        WHERE o.business_id = ?
          AND o.order_status != '${DbConstants.orderStatusCancelled}'
          AND strftime(
            CASE 
              WHEN ? = 'day' THEN '%Y-%m-%d' 
              WHEN ? = 'week' THEN '%Y-%W'
              ELSE '%Y-%m' END,
            o.sale_date
          ) = ?
      ''',
        [businessId, period['type'], period['type'], period['key']],
      );

      if (rows.isNotEmpty) {
        final r = rows.first;
        final now = DateTime.now().toIso8601String();
        await db.rawInsert(
          '''
          INSERT INTO ${DbConstants.analyticsCacheTable}
            (business_id, period_type, period_key,
             total_revenue, total_cost, total_profit,
             total_orders, total_sqft_sold, transport_revenue,
             total_returns, refund_total, updated_at)
          VALUES (?,?,?,?,?,?,?,?,?,?,?,?)
          ON CONFLICT(business_id, period_type, period_key) DO UPDATE SET
            total_revenue     = excluded.total_revenue,
            total_cost        = excluded.total_cost,
            total_profit      = excluded.total_profit,
            total_orders      = excluded.total_orders,
            total_sqft_sold   = excluded.total_sqft_sold,
            transport_revenue = excluded.transport_revenue,
            total_returns     = excluded.total_returns,
            refund_total      = excluded.refund_total,
            updated_at        = excluded.updated_at
        ''',
          [
            businessId,
            period['type'],
            period['key'],
            r['revenue'],
            r['cost'],
            r['profit'],
            r['orders'],
            r['sqft_sold'],
            r['transport'],
            r['returns'],
            r['refunds'],
            now,
          ],
        );
      }
    }
  }

  /// Export the DB file to Downloads (Android) or Documents (iOS/desktop).
  Future<String?> exportDatabaseToDownloads() async {
    final dir = await getApplicationSupportDirectory();
    final dbFile = File(join(dir.path, 'db', DbConstants.dbName));
    if (!await dbFile.exists()) return null;

    Directory targetDir;
    if (Platform.isAndroid) {
      if (!await Permission.storage.request().isGranted) return null;
      final ext = await getExternalStorageDirectory();
      final parts = ext!.path.split('/');
      final idx = parts.indexOf('Android');
      targetDir = Directory('${parts.sublist(0, idx).join('/')}/Download');
    } else {
      targetDir = await getApplicationDocumentsDirectory();
    }

    final dest = join(targetDir.path, DbConstants.dbName);
    await dbFile.copy(dest);
    return dest;
  }

  /// Wipe and recreate — dev/testing only.
  Future<void> deleteDatabaseFile() async {
    final dir = await getApplicationSupportDirectory();
    final path = join(dir.path, 'db', DbConstants.dbName);
    await deleteDatabase(path);
    _database = null;
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) await db.close();
    _database = null;
  }
}
