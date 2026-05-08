import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';

abstract class ReturnRepository {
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
  });
}

class ReturnLineItem {
  final String orderItemId;
  final int productId;
  final int? variantId;
  final int? batchId;
  final double returnQty;
  final double unitPrice;

  const ReturnLineItem({
    required this.orderItemId,
    required this.productId,
    this.variantId,
    this.batchId,
    required this.returnQty,
    required this.unitPrice,
  });
}
