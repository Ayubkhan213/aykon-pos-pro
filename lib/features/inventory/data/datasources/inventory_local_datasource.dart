import 'package:pos/features/inventory/data/models/variant_model.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/sqlite_helper.dart';
import '../../../../core/constants/db_constants.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/supplier_model.dart';
import '../models/inventory_batch_model.dart';
import '../models/stock_entry_model.dart';

abstract class InventoryLocalDataSource {
  Future<List<CategoryModel>> getCategories(String businessId);
  Future<void> addCategory(CategoryModel category);
  Future<List<SupplierModel>> getSuppliers(String businessId);
  Future<void> addSupplier(SupplierModel supplier);
  Future<List<ProductModel>> getProducts(String businessId);
  Future<int> addProduct(ProductModel product);
  Future<void> stockIn(InventoryBatchModel batch);
  Future<ProductModel?> getProductById(int productId);
  Future<void> updateProduct(ProductModel product);

  // Variants
  Future<void> addVariant(VariantModel variant);
  Future<void> updateVariant(VariantModel variant);
  Future<List<VariantModel>> getVariantsForProduct(int productId);
  // Batches
  Future<List<InventoryBatchModel>> getBatchesForProduct(int productId);
  Future<void> updateBatch(InventoryBatchModel batch);

  // Stock Entries
  Future<List<StockEntryModel>> getStockEntries(String businessId);
  Future<void> adjustStock(int productId, double quantity, String type, String notes, {int? variantId});
  Future<void> adjustBatchStock(int batchId, double quantity, String type, String notes);
}

class InventoryLocalDataSourceImpl implements InventoryLocalDataSource {
  final SqliteHelper sqliteHelper;

  InventoryLocalDataSourceImpl({required this.sqliteHelper});

  @override
  Future<List<CategoryModel>> getCategories(String businessId) async {
    final db = await sqliteHelper.database;
    final maps = await db.query(
      DbConstants.categoryTable,
      where: '${DbConstants.businessId} = ?',
      whereArgs: [businessId],
    );
    return maps.map((e) => CategoryModel.fromMap(e)).toList();
  }

  @override
  Future<void> addCategory(CategoryModel category) async {
    final db = await sqliteHelper.database;
    await db.insert(
      DbConstants.categoryTable,
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<SupplierModel>> getSuppliers(String businessId) async {
    final db = await sqliteHelper.database;
    final maps = await db.query(
      DbConstants.suppliersTable,
      where: '${DbConstants.businessId} = ?',
      whereArgs: [businessId],
    );
    return maps.map((e) => SupplierModel.fromMap(e)).toList();
  }

  @override
  Future<void> addSupplier(SupplierModel supplier) async {
    final db = await sqliteHelper.database;
    await db.insert(
      DbConstants.suppliersTable,
      supplier.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<ProductModel>> getProducts(String businessId) async {
    final db = await sqliteHelper.database;
    final maps = await db.query(
      DbConstants.productsTable,
      where: '${DbConstants.businessId} = ?',
      whereArgs: [businessId],
    );
    return maps.map((e) => ProductModel.fromMap(e)).toList();
  }

  @override
  Future<int> addProduct(ProductModel product) async {
    final db = await sqliteHelper.database;
    return await db.insert(
      DbConstants.productsTable,
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> stockIn(InventoryBatchModel batch) async {
    final db = await sqliteHelper.database;
    await db.transaction((txn) async {
      // 1. Insert Batch
      final batchId = await txn.insert(DbConstants.inventoryBatchTable, batch.toMap());

      // 2. Insert Stock Entry (Audit)
      await txn.insert(DbConstants.stockEntriesTable, {
        DbConstants.productId: batch.productId,
        DbConstants.batchId: batchId,
        DbConstants.supplierId: batch.supplierId,
        DbConstants.stockType: 'IN',
        DbConstants.stockQuantity: batch.initialQty,
        DbConstants.stockCostPrice: batch.costPrice,
        DbConstants.createdAt: DateTime.now().toIso8601String(),
      });
    });
  }

  @override
  Future<ProductModel?> getProductById(int productId) async {
    final db = await sqliteHelper.database;
    final maps = await db.query(
      DbConstants.productsTable,
      where: '${DbConstants.id} = ?',
      whereArgs: [productId],
    );
    if (maps.isEmpty) return null;
    return ProductModel.fromMap(maps.first);
  }

  @override
  Future<void> updateProduct(ProductModel product) async {
    final db = await sqliteHelper.database;
    await db.update(
      DbConstants.productsTable,
      product.toMap(),
      where: '${DbConstants.id} = ?',
      whereArgs: [product.id],
    );
  }

  @override
  Future<void> addVariant(VariantModel variant) async {
    final db = await sqliteHelper.database;
    await db.insert(
      DbConstants.productVariantsTable,
      variant.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateVariant(VariantModel variant) async {
    final db = await sqliteHelper.database;
    await db.update(
      DbConstants.productVariantsTable,
      variant.toMap(),
      where: '${DbConstants.id} = ?',
      whereArgs: [variant.id],
    );
  }

  @override
  Future<List<VariantModel>> getVariantsForProduct(int productId) async {
    final db = await sqliteHelper.database;
    final maps = await db.query(
      DbConstants.productVariantsTable,
      where: '${DbConstants.productId} = ?',
      whereArgs: [productId],
    );
    return maps.map((e) => VariantModel.fromMap(e)).toList();
  }

  @override
  Future<List<InventoryBatchModel>> getBatchesForProduct(int productId) async {
    final db = await sqliteHelper.database;
    final maps = await db.query(
      DbConstants.inventoryBatchTable,
      where: '${DbConstants.productId} = ? AND ${DbConstants.currentQty} > 0',
      whereArgs: [productId],
      orderBy: '${DbConstants.createdAt} ASC',
    );
    return maps.map((e) => InventoryBatchModel.fromMap(e)).toList();
  }

  @override
  Future<void> updateBatch(InventoryBatchModel batch) async {
    final db = await sqliteHelper.database;
    await db.update(
      DbConstants.inventoryBatchTable,
      batch.toMap(),
      where: '${DbConstants.id} = ?',
      whereArgs: [batch.id],
    );
  }

  @override
  Future<List<StockEntryModel>> getStockEntries(String businessId) async {
    final db = await sqliteHelper.database;
    final maps = await db.rawQuery('''
      SELECT se.*, p.${DbConstants.productName} 
      FROM ${DbConstants.stockEntriesTable} se
      JOIN ${DbConstants.productsTable} p ON se.${DbConstants.productId} = p.${DbConstants.id}
      WHERE p.${DbConstants.businessId} = ?
      ORDER BY se.${DbConstants.createdAt} DESC
    ''', [businessId]);
    return maps.map((e) => StockEntryModel.fromMap(e)).toList();
  }

  @override
  Future<void> adjustStock(int productId, double quantity, String type, String notes, {int? variantId}) async {
    final db = await sqliteHelper.database;
    await db.transaction((txn) async {
      // 1. Update Product running total
      await txn.rawUpdate('''
        UPDATE ${DbConstants.productsTable}
        SET ${DbConstants.currentStock} = ${DbConstants.currentStock} + ?,
            ${DbConstants.updatedAt} = ?
        WHERE ${DbConstants.id} = ?
      ''', [quantity, DateTime.now().toIso8601String(), productId]);

      // 2. Update Variant if provided
      if (variantId != null) {
        await txn.rawUpdate('''
          UPDATE ${DbConstants.productVariantsTable}
          SET ${DbConstants.variantStock} = ${DbConstants.variantStock} + ?,
              ${DbConstants.updatedAt} = ?
          WHERE ${DbConstants.id} = ?
        ''', [quantity, DateTime.now().toIso8601String(), variantId]);
      }

      // 3. Create Stock Entry
      await txn.insert(DbConstants.stockEntriesTable, {
        DbConstants.productId: productId,
        DbConstants.variantId: variantId,
        DbConstants.stockType: type,
        DbConstants.stockQuantity: quantity,
        DbConstants.notes: notes,
        DbConstants.stockReferenceType: 'manual',
        DbConstants.createdAt: DateTime.now().toIso8601String(),
      });
    });
  }

  @override
  Future<void> adjustBatchStock(int batchId, double quantity, String type, String notes) async {
    final db = await sqliteHelper.database;
    await db.transaction((txn) async {
      // 1. Get Batch Info
      final batchMaps = await txn.query(
        DbConstants.inventoryBatchTable,
        where: '${DbConstants.id} = ?',
        whereArgs: [batchId],
      );
      if (batchMaps.isEmpty) return;
      final batch = InventoryBatchModel.fromMap(batchMaps.first);

      // 2. Update Batch Quantity
      await txn.rawUpdate('''
        UPDATE ${DbConstants.inventoryBatchTable}
        SET ${DbConstants.currentQty} = ${DbConstants.currentQty} + ?,
            ${DbConstants.updatedAt} = ?
        WHERE ${DbConstants.id} = ?
      ''', [quantity, DateTime.now().toIso8601String(), batchId]);

      // 3. Update Product Quantity
      await txn.rawUpdate('''
        UPDATE ${DbConstants.productsTable}
        SET ${DbConstants.currentStock} = ${DbConstants.currentStock} + ?,
            ${DbConstants.updatedAt} = ?
        WHERE ${DbConstants.id} = ?
      ''', [quantity, DateTime.now().toIso8601String(), batch.productId]);

      // 4. Update Variant if exists
      if (batch.variantId != null) {
        await txn.rawUpdate('''
          UPDATE ${DbConstants.productVariantsTable}
          SET ${DbConstants.variantStock} = ${DbConstants.variantStock} + ?,
              ${DbConstants.updatedAt} = ?
          WHERE ${DbConstants.id} = ?
        ''', [quantity, DateTime.now().toIso8601String(), batch.variantId]);
      }

      // 5. Create Stock Entry
      await txn.insert(DbConstants.stockEntriesTable, {
        DbConstants.productId: batch.productId,
        DbConstants.variantId: batch.variantId,
        DbConstants.batchId: batchId,
        DbConstants.stockType: type,
        DbConstants.stockQuantity: quantity,
        DbConstants.notes: notes,
        DbConstants.stockReferenceType: 'batch_adjustment',
        DbConstants.createdAt: DateTime.now().toIso8601String(),
      });
    });
  }
}
