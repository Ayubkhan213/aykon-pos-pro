import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/pos_repository.dart';
import '../../domain/entities/order.dart' as entity;
import 'cart_event.dart';
import 'cart_state.dart';
import 'package:pos/features/pos/domain/entities/cart_item.dart';
import '../../domain/entities/customer.dart';
import '../../../../core/constants/db_constants.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final POSRepository posRepository;
  final List<CartItem> _items = [];
  Customer? _selectedCustomer;

  CartBloc({required this.posRepository}) : super(CartInitial()) {
    on<AddToCart>(_onAddToCart);
    on<RemoveFromCart>(_onRemoveFromCart);
    on<ClearCart>(_onClearCart);
    on<Checkout>(_onCheckout);
    on<SavePending>(_onSavePending);
    on<SelectCustomer>(_onSelectCustomer);
  }

  void _onAddToCart(AddToCart event, Emitter<CartState> emit) {
    final index = _items.indexWhere((i) => 
      i.product.id == event.item.product.id && 
      i.variant?.id == event.item.variant?.id &&
      i.unitPrice == event.item.unitPrice &&
      i.roomWidth == event.item.roomWidth &&
      i.roomLength == event.item.roomLength
    );

    if (index != -1) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + event.item.quantity,
      );
    } else {
      _items.add(event.item);
    }

    _emitUpdatedState(emit);
  }

  void _onRemoveFromCart(RemoveFromCart event, Emitter<CartState> emit) {
    _items.removeWhere((i) => i.id == event.itemId);
    _emitUpdatedState(emit);
  }

  void _onClearCart(ClearCart event, Emitter<CartState> emit) {
    _items.clear();
    _emitUpdatedState(emit);
  }

  Future<void> _onCheckout(Checkout event, Emitter<CartState> emit) async {
    if (_items.isEmpty) return;

    emit(CheckoutLoading());
    try {
      final total = _items.fold(0.0, (sum, item) => sum + item.total);
      final now = DateTime.now();
      
      final order = entity.Order(
        businessId: event.businessId,
        customerId: _selectedCustomer?.id,
        orderNumber: 'ORD-${now.millisecondsSinceEpoch}',
        subtotal: total,
        totalAmount: total,
        paidAmount: event.paidAmount,
        outstanding: total - event.paidAmount,
        status: (total - event.paidAmount) <= 0 ? DbConstants.orderStatusCompleted : DbConstants.orderStatusPartial,
        saleDate: now,
        createdAt: now,
        updatedAt: now,
        items: _items.map((i) => entity.OrderItem(
          id: i.id,
          orderId: 0, // Will be set by repository
          itemId: i.product.id!,
          variantId: i.variant?.id,
          quantity: i.quantity,
          unitPrice: i.unitPrice,
          costPriceSnapshot: 0.0, // Will be set by repository from batch
          lineTotal: i.total,
          lineProfit: 0.0, // Will be calculated by repository
          roomDimensions: i.roomWidth != null ? '${i.roomWidth}x${i.roomLength}' : null,
        )).toList(),
      );

      final orderId = await posRepository.saveOrder(order);

      if (event.paidAmount > 0) {
        await posRepository.addPayment(entity.OrderPayment(
          orderId: orderId,
          paymentMethod: event.paymentMethod,
          paidAmount: event.paidAmount,
          paymentDate: now,
          createdAt: now,
        ));
      }

      _items.clear();
      emit(CheckoutSuccess());
      _emitUpdatedState(emit);
    } catch (e) {
      emit(CheckoutError(e.toString()));
    }
  }

  Future<void> _onSavePending(SavePending event, Emitter<CartState> emit) async {
    if (_items.isEmpty) return;

    emit(CheckoutLoading());
    try {
      final total = _items.fold(0.0, (sum, item) => sum + item.total);
      final now = DateTime.now();
      
      final order = entity.Order(
        businessId: event.businessId,
        customerId: _selectedCustomer?.id,
        orderNumber: 'ORD-${now.millisecondsSinceEpoch}',
        subtotal: total,
        totalAmount: total,
        paidAmount: 0.0,
        outstanding: total,
        status: DbConstants.orderStatusPending,
        saleDate: now,
        createdAt: now,
        updatedAt: now,
        items: _items.map((i) => entity.OrderItem(
          id: i.id,
          orderId: 0,
          itemId: i.product.id!,
          variantId: i.variant?.id,
          quantity: i.quantity,
          unitPrice: i.unitPrice,
          costPriceSnapshot: 0.0,
          lineTotal: i.total,
          lineProfit: 0.0,
          roomDimensions: i.roomWidth != null ? '${i.roomWidth}x${i.roomLength}' : null,
        )).toList(),
      );

      await posRepository.saveOrder(order);

      _items.clear();
      emit(CheckoutSuccess());
      _emitUpdatedState(emit);
    } catch (e) {
      emit(CheckoutError(e.toString()));
    }
  }

  void _onSelectCustomer(SelectCustomer event, Emitter<CartState> emit) {
    _selectedCustomer = event.customer;
    _emitUpdatedState(emit);
  }

  void _emitUpdatedState(Emitter<CartState> emit) {
    final total = _items.fold(0.0, (sum, item) => sum + item.total);
    emit(CartUpdated(items: List.from(_items), totalAmount: total, selectedCustomer: _selectedCustomer));
  }
}
