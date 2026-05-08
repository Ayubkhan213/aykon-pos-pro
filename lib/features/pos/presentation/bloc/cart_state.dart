import 'package:equatable/equatable.dart';
import 'package:pos/features/pos/domain/entities/cart_item.dart';
import 'package:pos/features/pos/domain/entities/customer.dart';

abstract class CartState extends Equatable {
  const CartState();
  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {}

class CartUpdated extends CartState {
  final List<CartItem> items;
  final double totalAmount;
  final Customer? selectedCustomer;

  const CartUpdated({required this.items, required this.totalAmount, this.selectedCustomer});

  @override
  List<Object?> get props => [items, totalAmount, selectedCustomer];
}

class CheckoutLoading extends CartState {}

class CheckoutSuccess extends CartState {}

class CheckoutError extends CartState {
  final String message;
  const CheckoutError(this.message);
  @override
  List<Object?> get props => [message];
}
