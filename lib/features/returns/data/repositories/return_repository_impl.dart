import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/database/sqlite_helper.dart';
import '../../../../core/constants/db_constants.dart';
import '../../domain/repositories/return_repository.dart';

class ReturnRepositoryImpl implements ReturnRepository {
  final SqliteHelper sqliteHelper;

  ReturnRepositoryImpl(this.sqliteHelper);

  @override
  Future<Either<Failure, int>> processReturn({
    required String businessId,
    required int originalOrderId,
    required String returnReason,
    required double refundAmount,
    required String refundMethod,
    required bool restockItems,
    required String performedByUserId,
    required List<ReturnLineItem> items,
    String? notes,
  }) async {
    try {
      final db = await sqliteHelper.database;
      final now = DateTime.now().toIso8601String();
      final today = now.substring(0, 10);
      final month = now.substring(0, 7);
      late int returnId;

      await db.transaction((txn) async {
        // 1. Insert order_returns header
        returnId = await txn.insert(DbConstants.orderReturnsTable, {
          DbConstants.businessId: businessId,
          DbConstants.orderId: originalOrderId,
          DbConstants.returnReason: returnReason,
          DbConstants.refundAmount: refundAmount,
          DbConstants.refundMethod: refundMethod,
          DbConstants.restockItems: restockItems ? 1 : 0,
          DbConstants.returnedBy: performedByUserId,
          DbConstants.notes: notes,
          DbConstants.returnDate: today,
          DbConstants.createdAt: now,
          DbConstants.updatedAt: now,
        });

        for (final item in items) {
          // 2. Insert return item record
          await txn.insert(DbConstants.orderReturnItemsTable, {
            DbConstants.returnId: returnId,
            DbConstants.orderItemId: item.orderItemId,
            DbConstants.productId: item.productId,
            DbConstants.variantId: item.variantId,
            DbConstants.batchId: item.batchId,
            DbConstants.returnQty: item.returnQty,
            DbConstants.returnUnitPrice: item.unitPrice,
            DbConstants.returnLineTotal: item.returnQty * item.unitPrice,
            DbConstants.createdAt: now,
          });

          // 3. Update order_items returned qty
          await txn.rawUpdate('''
            UPDATE ${DbConstants.orderItemsTable}
            SET ${DbConstants.returnedQty} = ${DbConstants.returnedQty} + ?,
                ${DbConstants.isReturned}  = CASE
                  WHEN (${DbConstants.returnedQty} + ? >= ${DbConstants.quantity}) THEN 1
                  ELSE 0 END,
                ${DbConstants.updatedAt}   = ?
            WHERE ${DbConstants.id} = ?
          ''', [item.returnQty, item.returnQty, now, item.orderItemId]);

          if (restockItems) {
            // Restore batch qty
            if (item.batchId != null) {
              await txn.rawUpdate('''
                UPDATE ${DbConstants.inventoryBatchTable}
                SET ${DbConstants.currentQty} = ${DbConstants.currentQty} + ?,
                    ${DbConstants.updatedAt}  = ?
                WHERE ${DbConstants.id} = ?
              ''', [item.returnQty, now, item.batchId]);
            }

            // Restore product running stock total
            await txn.rawUpdate('''
              UPDATE ${DbConstants.productsTable}
              SET ${DbConstants.currentStock} = ${DbConstants.currentStock} + ?,
                  ${DbConstants.updatedAt}    = ?
              WHERE ${DbConstants.id} = ?
            ''', [item.returnQty, now, item.productId]);

            // Restore variant stock
            if (item.variantId != null) {
              await txn.rawUpdate('''
                UPDATE ${DbConstants.productVariantsTable}
                SET ${DbConstants.variantStock} = ${DbConstants.variantStock} + ?,
                    ${DbConstants.updatedAt}    = ?
                WHERE ${DbConstants.id} = ?
              ''', [item.returnQty, now, item.variantId]);
            }

            // Insert stock_entries row
            await txn.insert(DbConstants.stockEntriesTable, {
              DbConstants.productId: item.productId,
              DbConstants.batchId: item.batchId,
              DbConstants.variantId: item.variantId,
              DbConstants.stockType: 'RETURN',
              DbConstants.stockQuantity: item.returnQty,
              DbConstants.stockSellingPrice: item.unitPrice,
              DbConstants.stockReferenceId: returnId.toString(),
              DbConstants.stockReferenceType: 'order_return',
              DbConstants.performedBy: performedByUserId,
              DbConstants.notes: 'Return #$returnId',
              DbConstants.createdAt: now,
            });
          }
        }

        // 4. Update original order status
        final remaining = await txn.rawQuery('''
          SELECT SUM(quantity - returned_qty) AS remaining
          FROM ${DbConstants.orderItemsTable}
          WHERE ${DbConstants.orderId} = ?
        ''', [originalOrderId]);
        final rem = (remaining.first['remaining'] as num?)?.toDouble() ?? 0;

        await txn.update(
          DbConstants.ordersTable,
          {
            DbConstants.orderStatus: rem <= 0 ? 'returned' : 'partial',
            DbConstants.updatedAt: now,
          },
          where: '${DbConstants.id} = ?',
          whereArgs: [originalOrderId],
        );

        // 5. Rebuild analytics cache
        await sqliteHelper.rebuildAnalyticsCache(
          txn,
          businessId: businessId,
          dayKey: today,
          weekKey: today,
          monthKey: month,
        );
      });

      return Right(returnId);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
