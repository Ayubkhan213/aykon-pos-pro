import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/pos_repository.dart';
import 'sales_event.dart';
import 'sales_state.dart';

class SalesBloc extends Bloc<SalesEvent, SalesState> {
  final POSRepository repository;

  SalesBloc({required this.repository}) : super(SalesInitial()) {
    on<LoadOrders>(_onLoadOrders);
    on<LoadOrderDetails>(_onLoadOrderDetails);
    on<AddPaymentEvent>(_onAddPayment);
    on<RevertOrderEvent>(_onRevertOrder);
    on<LoadAnalytics>(_onLoadAnalytics);
  }

  Future<void> _onLoadOrders(LoadOrders event, Emitter<SalesState> emit) async {
    emit(SalesLoading());
    try {
      final orders = await repository.getOrders(event.businessId);
      emit(SalesLoaded(orders: orders));
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }

  Future<void> _onLoadOrderDetails(LoadOrderDetails event, Emitter<SalesState> emit) async {
    final currentState = state;
    if (currentState is SalesLoaded) {
      emit(currentState.copyWith(isOperationLoading: true));
    } else {
      emit(SalesLoading());
    }

    try {
      final order = await repository.getOrderById(event.orderId);
      final payments = await repository.getOrderPayments(event.orderId);
      
      if (state is SalesLoaded) {
        emit((state as SalesLoaded).copyWith(
          selectedOrder: order,
          selectedOrderPayments: payments,
          isOperationLoading: false,
        ));
      } else {
        emit(SalesLoaded(
          selectedOrder: order,
          selectedOrderPayments: payments,
        ));
      }
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }

  Future<void> _onAddPayment(AddPaymentEvent event, Emitter<SalesState> emit) async {
    if (state is SalesLoaded) {
      emit((state as SalesLoaded).copyWith(isOperationLoading: true));
    }

    try {
      await repository.addPayment(event.payment);
      if (state is SalesLoaded) {
        emit((state as SalesLoaded).copyWith(
          isOperationLoading: false,
          successMessage: 'Payment of \$${event.payment.paidAmount.toStringAsFixed(2)} added successfully!',
        ));
      }
      add(LoadOrderDetails(event.payment.orderId));
      add(LoadOrders(event.businessId));
    } catch (e) {
      if (state is SalesLoaded) {
        emit((state as SalesLoaded).copyWith(isOperationLoading: false, errorMessage: e.toString()));
      }
    }
  }

  Future<void> _onRevertOrder(RevertOrderEvent event, Emitter<SalesState> emit) async {
    if (state is SalesLoaded) {
      emit((state as SalesLoaded).copyWith(isOperationLoading: true));
    }

    try {
      await repository.revertOrder(event.orderId, event.businessId);
      add(LoadOrders(event.businessId));
      add(LoadOrderDetails(event.orderId));
    } catch (e) {
      if (state is SalesLoaded) {
        emit((state as SalesLoaded).copyWith(isOperationLoading: false, errorMessage: e.toString()));
      }
    }
  }

  Future<void> _onLoadAnalytics(LoadAnalytics event, Emitter<SalesState> emit) async {
    final currentState = state;
    if (currentState is SalesLoaded) {
      emit(currentState.copyWith(isOperationLoading: true));
    } else {
      emit(SalesLoading());
    }

    try {
      final data = await repository.getAnalytics(event.businessId, event.filter);
      if (state is SalesLoaded) {
        emit((state as SalesLoaded).copyWith(analyticsData: data, isOperationLoading: false));
      } else {
        emit(SalesLoaded(analyticsData: data));
      }
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }
}
