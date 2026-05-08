import 'package:equatable/equatable.dart';
import '../../domain/entities/order.dart';

abstract class SalesEvent extends Equatable {
  const SalesEvent();

  @override
  List<Object?> get props => [];
}

class LoadOrders extends SalesEvent {
  final String businessId;
  const LoadOrders(this.businessId);

  @override
  List<Object?> get props => [businessId];
}

class LoadOrderDetails extends SalesEvent {
  final int orderId;
  const LoadOrderDetails(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class AddPaymentEvent extends SalesEvent {
  final OrderPayment payment;
  final String businessId;
  const AddPaymentEvent(this.payment, this.businessId);

  @override
  List<Object?> get props => [payment, businessId];
}

class RevertOrderEvent extends SalesEvent {
  final int orderId;
  final String businessId;
  const RevertOrderEvent(this.orderId, this.businessId);

  @override
  List<Object?> get props => [orderId, businessId];
}

class LoadAnalytics extends SalesEvent {
  final String businessId;
  final String filter; // 'today', 'yesterday', 'week', 'month'
  const LoadAnalytics(this.businessId, this.filter);

  @override
  List<Object?> get props => [businessId, filter];
}
