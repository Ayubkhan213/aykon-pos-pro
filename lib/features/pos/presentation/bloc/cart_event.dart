import 'package:equatable/equatable.dart';
import 'package:pos/features/pos/domain/entities/cart_item.dart';
import 'package:pos/features/pos/domain/entities/customer.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

class AddToCart extends CartEvent {
  final CartItem item;
  const AddToCart(this.item);
  @override
  List<Object?> get props => [item];
}

class RemoveFromCart extends CartEvent {
  final String itemId;
  const RemoveFromCart(this.itemId);
  @override
  List<Object?> get props => [itemId];
}

class ClearCart extends CartEvent {}

class Checkout extends CartEvent {
  final String businessId;
  final double paidAmount;
  final String paymentMethod;
  const Checkout({required this.businessId, this.paidAmount = 0.0, this.paymentMethod = 'cash'});
  @override
  List<Object?> get props => [businessId, paidAmount, paymentMethod];
}

class SavePending extends CartEvent {
  final String businessId;
  const SavePending(this.businessId);
  @override
  List<Object?> get props => [businessId];
}

class SelectCustomer extends CartEvent {
  final Customer? customer;
  const SelectCustomer(this.customer);
  @override
  List<Object?> get props => [customer];
}
