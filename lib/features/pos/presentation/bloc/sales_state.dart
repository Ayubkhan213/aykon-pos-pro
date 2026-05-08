import 'package:equatable/equatable.dart';
import '../../domain/entities/order.dart';

abstract class SalesState extends Equatable {
  const SalesState();

  @override
  List<Object?> get props => [];
}

class SalesInitial extends SalesState {}

class SalesLoading extends SalesState {}

class SalesLoaded extends SalesState {
  final List<Order> orders;
  final Order? selectedOrder;
  final List<OrderPayment> selectedOrderPayments;
  final Map<String, dynamic> analyticsData;
  final bool isOperationLoading;
  final String? errorMessage;
  final String? successMessage;

  const SalesLoaded({
    this.orders = const [],
    this.selectedOrder,
    this.selectedOrderPayments = const [],
    this.analyticsData = const {},
    this.isOperationLoading = false,
    this.errorMessage,
    this.successMessage,
  });

  SalesLoaded copyWith({
    List<Order>? orders,
    Order? selectedOrder,
    List<OrderPayment>? selectedOrderPayments,
    Map<String, dynamic>? analyticsData,
    bool? isOperationLoading,
    String? errorMessage,
    String? successMessage,
  }) {
    return SalesLoaded(
      orders: orders ?? this.orders,
      selectedOrder: selectedOrder ?? this.selectedOrder,
      selectedOrderPayments: selectedOrderPayments ?? this.selectedOrderPayments,
      analyticsData: analyticsData ?? this.analyticsData,
      isOperationLoading: isOperationLoading ?? this.isOperationLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }

  @override
  List<Object?> get props => [
        orders,
        selectedOrder,
        selectedOrderPayments,
        analyticsData,
        isOperationLoading,
        errorMessage,
        successMessage,
      ];
}

class SalesError extends SalesState {
  final String message;
  const SalesError(this.message);

  @override
  List<Object?> get props => [message];
}
