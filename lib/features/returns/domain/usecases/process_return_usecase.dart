import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/return_repository.dart';

class ProcessReturnUseCase implements UseCase<int, ReturnParams> {
  final ReturnRepository repository;

  ProcessReturnUseCase(this.repository);

  @override
  Future<Either<Failure, int>> call(ReturnParams params) async {
    return await repository.processReturn(
      businessId: params.businessId,
      originalOrderId: params.originalOrderId,
      returnReason: params.returnReason,
      refundAmount: params.refundAmount,
      refundMethod: params.refundMethod,
      restockItems: params.restockItems,
      performedByUserId: params.performedByUserId,
      items: params.items,
      notes: params.notes,
    );
  }
}

class ReturnParams {
  final String businessId;
  final int originalOrderId;
  final String returnReason;
  final double refundAmount;
  final String refundMethod;
  final bool restockItems;
  final String performedByUserId;
  final List<ReturnLineItem> items;
  final String? notes;

  const ReturnParams({
    required this.businessId,
    required this.originalOrderId,
    required this.returnReason,
    required this.refundAmount,
    required this.refundMethod,
    required this.restockItems,
    required this.performedByUserId,
    required this.items,
    this.notes,
  });
}
