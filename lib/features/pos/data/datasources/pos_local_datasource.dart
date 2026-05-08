import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/sqlite_helper.dart';
import '../../../../core/constants/db_constants.dart';
import '../models/order_model.dart';
import '../models/customer_model.dart';
import '../../domain/entities/order.dart';

abstract class POSLocalDataSource {
  Future<int> saveOrder(OrderModel order);
  Future<List<OrderModel>> getOrders(String businessId, {String? status});
  Future<OrderModel?> getOrderById(int orderId);
  Future<void> addPayment(OrderPaymentModel payment);
  Future<List<OrderPaymentModel>> getOrderPayments(int orderId);
  Future<void> revertOrder(int orderId, String businessId);
  Future<Map<String, dynamic>> getAnalytics(String businessId, String filter);
  
  // Customers
  Future<int> saveCustomer(CustomerModel customer);
  Future<List<CustomerModel>> getCustomers(String businessId);
  Future<CustomerModel?> getCustomerById(int customerId);
  Future<List<CustomerModel>> searchCustomers(String businessId, String query);
}

class POSLocalDataSourceImpl implements POSLocalDataSource {
  final SqliteHelper sqliteHelper;

  POSLocalDataSourceImpl({required this.sqliteHelper});

  @override
  Future<int> saveOrder(OrderModel order) async {
    final db = await sqliteHelper.database;
    return await db.transaction((txn) async {
      // 1. Insert Order Header
      final orderId = await txn.insert(
        DbConstants.ordersTable,
        order.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // 2. Insert Order Items & Deduct Stock
      if (order.items != null) {
        for (final item in order.items!) {
          double remainingToDeduct = item.quantity;

          // Get batches for FIFO deduction
          final List<Map<String, dynamic>> batches = await txn.query(
            DbConstants.inventoryBatchTable,
            where: '${DbConstants.productId} = ? AND ${DbConstants.currentQty} > 0',
            whereArgs: [item.itemId],
            orderBy: '${DbConstants.createdAt} ASC',
          );

          for (final batchMap in batches) {
            if (remainingToDeduct <= 0) break;

            final int batchId = batchMap[DbConstants.id] as int;
            final double currentQty = (batchMap[DbConstants.currentQty] as num).toDouble();
            final double costPrice = (batchMap[DbConstants.trueCostPerUnit] as num).toDouble();

            final double deductFromThisBatch = remainingToDeduct > currentQty ? currentQty : remainingToDeduct;

            // Update batch qty
            await txn.rawUpdate('''
              UPDATE ${DbConstants.inventoryBatchTable}
              SET ${DbConstants.currentQty} = ${DbConstants.currentQty} - ?,
                  ${DbConstants.updatedAt}  = ?
              WHERE ${DbConstants.id} = ?
            ''', [deductFromThisBatch, DateTime.now().toIso8601String(), batchId]);

            // Create Order Item record for this batch segment
            // Note: If an item spans multiple batches, we might need multiple order_item rows or just store the primary batch.
            // For simplicity and exact revert, I'll create one order_item per batch deduction.
            final orderItem = OrderItemModel(
              id: item.id + '_' + batchId.toString(),
              orderId: orderId,
              itemId: item.itemId,
              variantId: item.variantId,
              batchId: batchId,
              quantity: deductFromThisBatch,
              unitPrice: item.unitPrice,
              costPriceSnapshot: costPrice,
              lineTotal: deductFromThisBatch * item.unitPrice,
              lineProfit: (item.unitPrice - costPrice) * deductFromThisBatch,
              roomDimensions: item.roomDimensions,
              wasteQty: item.wasteQty,
            );

            await txn.insert(DbConstants.orderItemsTable, orderItem.toMap());

            remainingToDeduct -= deductFromThisBatch;

            // Stock Entry (Audit)
            await txn.insert(DbConstants.stockEntriesTable, {
              DbConstants.productId: item.itemId,
              DbConstants.batchId: batchId,
              DbConstants.variantId: item.variantId,
              DbConstants.stockType: 'OUT',
              DbConstants.stockQuantity: deductFromThisBatch,
              DbConstants.stockSellingPrice: item.unitPrice,
              DbConstants.stockReferenceId: orderId.toString(),
              DbConstants.stockReferenceType: 'order',
              DbConstants.createdAt: DateTime.now().toIso8601String(),
            });
          }

          // Update Main Product Stock
          await txn.rawUpdate('''
            UPDATE ${DbConstants.productsTable}
            SET ${DbConstants.currentStock} = ${DbConstants.currentStock} - ?,
                ${DbConstants.updatedAt}    = ?
            WHERE ${DbConstants.id} = ?
          ''', [item.quantity, DateTime.now().toIso8601String(), item.itemId]);

          // Update Variant Stock
          if (item.variantId != null) {
            await txn.rawUpdate('''
              UPDATE ${DbConstants.productVariantsTable}
              SET ${DbConstants.variantStock} = ${DbConstants.variantStock} - ?,
                  ${DbConstants.updatedAt}    = ?
              WHERE ${DbConstants.id} = ?
            ''', [item.quantity, DateTime.now().toIso8601String(), item.variantId]);
          }
        }
      }

      // 3. Rebuild Analytics Cache
      final now = DateTime.now();
      final nowStr = now.toIso8601String();
      // Week key: YYYY-WW (using simple week number calculation or just pass the date)
      // Actually, I'll use intl's DateFormat to be precise
      final weekKey = '${now.year}-${((now.day + 7) / 7).floor().toString().padLeft(2, '0')}'; 
      // Wait, let's use a more standard week calculation or just fix the call
      await sqliteHelper.rebuildAnalyticsCache(
        txn,
        businessId: order.businessId,
        dayKey: nowStr.substring(0, 10),
        weekKey: nowStr.substring(0, 10), // The helper handles strftime %W internally
        monthKey: nowStr.substring(0, 7),
      );

      return orderId;
    });
  }

  @override
  Future<List<OrderModel>> getOrders(String businessId, {String? status}) async {
    final db = await sqliteHelper.database;
    final maps = await db.rawQuery('''
      SELECT o.*, c.${DbConstants.customerName}, c.${DbConstants.customerPhone}
      FROM ${DbConstants.ordersTable} o
      LEFT JOIN ${DbConstants.customersTable} c ON o.${DbConstants.customerId} = c.${DbConstants.id}
      WHERE o.${DbConstants.businessId} = ?
      ${status != null ? ' AND o.${DbConstants.orderStatus} = ?' : ''}
      ORDER BY o.${DbConstants.saleDate} DESC
    ''', [businessId, if (status != null) status]);

    return maps.map((e) => OrderModel.fromMap(e)).toList();
  }

  @override
  Future<OrderModel?> getOrderById(int orderId) async {
    final db = await sqliteHelper.database;
    final maps = await db.rawQuery('''
      SELECT o.*, c.${DbConstants.customerName}, c.${DbConstants.customerPhone}
      FROM ${DbConstants.ordersTable} o
      LEFT JOIN ${DbConstants.customersTable} c ON o.${DbConstants.customerId} = c.${DbConstants.id}
      WHERE o.${DbConstants.id} = ?
    ''', [orderId]);

    if (maps.isEmpty) return null;

    final order = OrderModel.fromMap(maps.first);

    // Get Items
    final itemMaps = await db.query(
      DbConstants.orderItemsTable,
      where: '${DbConstants.orderId} = ?',
      whereArgs: [orderId],
    );
    final items = itemMaps.map((e) => OrderItemModel.fromMap(e)).toList();

    // Get Payments
    final paymentMaps = await db.query(
      DbConstants.orderPaymentsTable,
      where: '${DbConstants.orderId} = ?',
      whereArgs: [orderId],
    );
    final payments = paymentMaps.map((e) => OrderPaymentModel.fromMap(e)).toList();

    return OrderModel(
      id: order.id,
      businessId: order.businessId,
      customerId: order.customerId,
      orderNumber: order.orderNumber,
      orderType: order.orderType,
      originalOrderId: order.originalOrderId,
      subtotal: order.subtotal,
      taxAmount: order.taxAmount,
      discountAmount: order.discountAmount,
      transportCharge: order.transportCharge,
      totalAmount: order.totalAmount,
      paidAmount: order.paidAmount,
      outstanding: order.outstanding,
      status: order.status,
      notes: order.notes,
      saleDate: order.saleDate,
      createdAt: order.createdAt,
      updatedAt: order.updatedAt,
      items: items,
      payments: payments,
    );
  }

  @override
  Future<void> addPayment(OrderPaymentModel payment) async {
    final db = await sqliteHelper.database;
    await db.transaction((txn) async {
      await txn.insert(DbConstants.orderPaymentsTable, payment.toMap());

      // Update Order paid amount and outstanding
      final orderMap = await txn.query(
        DbConstants.ordersTable,
        columns: [DbConstants.paidAmount, DbConstants.totalAmount, DbConstants.businessId],
        where: '${DbConstants.id} = ?',
        whereArgs: [payment.orderId],
      );

      if (orderMap.isNotEmpty) {
        final double currentPaid = (orderMap.first[DbConstants.paidAmount] as num).toDouble();
        final double totalAmount = (orderMap.first[DbConstants.totalAmount] as num).toDouble();
        final String businessId = orderMap.first[DbConstants.businessId] as String;

        final double newPaid = currentPaid + payment.paidAmount;
        final double newOutstanding = totalAmount - newPaid;
        final String newStatus = newOutstanding <= 0 ? DbConstants.orderStatusCompleted : DbConstants.orderStatusPartial;

        await txn.update(
          DbConstants.ordersTable,
          {
            DbConstants.paidAmount: newPaid,
            DbConstants.outstanding: newOutstanding,
            DbConstants.orderStatus: newStatus,
            DbConstants.updatedAt: DateTime.now().toIso8601String(),
          },
          where: '${DbConstants.id} = ?',
          whereArgs: [payment.orderId],
        );

        // Rebuild Analytics
        final now = DateTime.now().toIso8601String();
        await sqliteHelper.rebuildAnalyticsCache(
          txn,
          businessId: businessId,
          dayKey: now.substring(0, 10),
          weekKey: now.substring(0, 10),
          monthKey: now.substring(0, 7),
        );
      }
    });
  }

  @override
  Future<List<OrderPaymentModel>> getOrderPayments(int orderId) async {
    final db = await sqliteHelper.database;
    final maps = await db.query(
      DbConstants.orderPaymentsTable,
      where: '${DbConstants.orderId} = ?',
      whereArgs: [orderId],
      orderBy: '${DbConstants.paymentDate} DESC',
    );
    return maps.map((e) => OrderPaymentModel.fromMap(e)).toList();
  }

  @override
  Future<void> revertOrder(int orderId, String businessId) async {
    final db = await sqliteHelper.database;
    await db.transaction((txn) async {
      // 1. Get Order Items to restore stock
      final itemMaps = await txn.query(
        DbConstants.orderItemsTable,
        where: '${DbConstants.orderId} = ?',
        whereArgs: [orderId],
      );

      for (final itemMap in itemMaps) {
        final int productId = itemMap[DbConstants.itemId] as int;
        final int? variantId = itemMap[DbConstants.variantId] as int?;
        final int? batchId = itemMap[DbConstants.batchId] as int?;
        final double qty = (itemMap[DbConstants.quantity] as num).toDouble();
        final String now = DateTime.now().toIso8601String();

        // Restore Batch
        if (batchId != null) {
          await txn.rawUpdate('''
            UPDATE ${DbConstants.inventoryBatchTable}
            SET ${DbConstants.currentQty} = ${DbConstants.currentQty} + ?,
                ${DbConstants.updatedAt}  = ?
            WHERE ${DbConstants.id} = ?
          ''', [qty, now, batchId]);
        }

        // Restore Product Stock
        await txn.rawUpdate('''
          UPDATE ${DbConstants.productsTable}
          SET ${DbConstants.currentStock} = ${DbConstants.currentStock} + ?,
              ${DbConstants.updatedAt}    = ?
          WHERE ${DbConstants.id} = ?
        ''', [qty, now, productId]);

        // Restore Variant Stock
        if (variantId != null) {
          await txn.rawUpdate('''
            UPDATE ${DbConstants.productVariantsTable}
            SET ${DbConstants.variantStock} = ${DbConstants.variantStock} + ?,
                ${DbConstants.updatedAt}    = ?
            WHERE ${DbConstants.id} = ?
          ''', [qty, now, variantId]);
        }

        // Insert Stock Entry (RETURN)
        await txn.insert(DbConstants.stockEntriesTable, {
          DbConstants.productId: productId,
          DbConstants.batchId: batchId,
          DbConstants.variantId: variantId,
          DbConstants.stockType: 'RETURN',
          DbConstants.stockQuantity: qty,
          DbConstants.stockReferenceId: orderId.toString(),
          DbConstants.stockReferenceType: 'order_revert',
          DbConstants.createdAt: now,
        });
      }

      // 2. Mark Order as Cancelled
      await txn.update(
        DbConstants.ordersTable,
        {
          DbConstants.orderStatus: DbConstants.orderStatusCancelled,
          DbConstants.updatedAt: DateTime.now().toIso8601String(),
        },
        where: '${DbConstants.id} = ?',
        whereArgs: [orderId],
      );

      // 3. Mark Payments as Refunded (Optional, but good for tracking)
      await txn.update(
        DbConstants.orderPaymentsTable,
        {
          DbConstants.paymentStatus: 'refunded',
          DbConstants.updatedAt: DateTime.now().toIso8601String(),
        },
        where: '${DbConstants.orderId} = ?',
        whereArgs: [orderId],
      );

      // 4. Rebuild Analytics
      final nowStr = DateTime.now().toIso8601String();
      await sqliteHelper.rebuildAnalyticsCache(
        txn,
        businessId: businessId,
        dayKey: nowStr.substring(0, 10),
        weekKey: nowStr.substring(0, 10),
        monthKey: nowStr.substring(0, 7),
      );
    });
  }

  @override
  Future<Map<String, dynamic>> getAnalytics(String businessId, String filter) async {
    final db = await sqliteHelper.database;
    final now = DateTime.now();
    String periodType = 'day';
    String periodKey = '';

    if (filter == 'today') {
      periodType = 'day';
      periodKey = DateFormat('yyyy-MM-dd').format(now);
    } else if (filter == 'yesterday') {
      periodType = 'day';
      periodKey = DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 1)));
    } else if (filter == 'week') {
      periodType = 'week';
      periodKey = DateFormat('yyyy-WW').format(now);
    } else if (filter == 'month') {
      periodType = 'month';
      periodKey = DateFormat('yyyy-MM').format(now);
    }

    final results = await db.query(
      DbConstants.analyticsCacheTable,
      where: '${DbConstants.businessId} = ? AND ${DbConstants.periodType} = ? AND ${DbConstants.periodKey} = ?',
      whereArgs: [businessId, periodType, periodKey],
    );

    if (results.isNotEmpty) {
      return results.first;
    } else {
      return {
        DbConstants.totalRevenue: 0.0,
        DbConstants.totalProfit: 0.0,
        DbConstants.totalCost: 0.0,
        DbConstants.totalOrders: 0,
        DbConstants.totalReturns: 0,
        DbConstants.refundTotal: 0.0,
      };
    }
  }

  // ── Customers ──────────────────────────────────────────────
  
  @override
  Future<int> saveCustomer(CustomerModel customer) async {
    final db = await sqliteHelper.database;
    return await db.insert(
      DbConstants.customersTable,
      customer.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<CustomerModel>> getCustomers(String businessId) async {
    final db = await sqliteHelper.database;
    final maps = await db.query(
      DbConstants.customersTable,
      where: '${DbConstants.businessId} = ?',
      whereArgs: [businessId],
      orderBy: '${DbConstants.customerName} ASC',
    );
    return maps.map((e) => CustomerModel.fromMap(e)).toList();
  }

  @override
  Future<CustomerModel?> getCustomerById(int customerId) async {
    final db = await sqliteHelper.database;
    final maps = await db.query(
      DbConstants.customersTable,
      where: '${DbConstants.id} = ?',
      whereArgs: [customerId],
    );
    if (maps.isEmpty) return null;
    return CustomerModel.fromMap(maps.first);
  }

  @override
  Future<List<CustomerModel>> searchCustomers(String businessId, String query) async {
    final db = await sqliteHelper.database;
    final maps = await db.query(
      DbConstants.customersTable,
      where: '${DbConstants.businessId} = ? AND (${DbConstants.customerName} LIKE ? OR ${DbConstants.customerPhone} LIKE ?)',
      whereArgs: [businessId, '%$query%', '%$query%'],
      orderBy: '${DbConstants.customerName} ASC',
    );
    return maps.map((e) => CustomerModel.fromMap(e)).toList();
  }
}
