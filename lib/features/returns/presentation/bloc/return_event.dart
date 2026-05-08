import 'package:equatable/equatable.dart';
import '../../domain/repositories/return_repository.dart';

abstract class ReturnEvent extends Equatable {
  const ReturnEvent();

  @override
  List<Object?> get props => [];
}

class ProcessReturnRequested extends ReturnEvent {
  final String businessId;
  final int originalOrderId;
  final String returnReason;
  final double refundAmount;
  final String refundMethod;
  final bool restockItems;
  final String performedByUserId;
  final List<ReturnLineItem> items;
  final String? notes;

  const ProcessReturnRequested({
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

  @override
  List<Object?> get props => [
    businessId,
    originalOrderId,
    returnReason,
    refundAmount,
    refundMethod,
    restockItems,
    performedByUserId,
    items,
    notes,
  ];
}
