import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/process_return_usecase.dart';
import 'return_event.dart';
import 'return_state.dart';

class ReturnBloc extends Bloc<ReturnEvent, ReturnState> {
  final ProcessReturnUseCase processReturnUseCase;

  ReturnBloc({required this.processReturnUseCase}) : super(ReturnInitial()) {
    on<ProcessReturnRequested>(_onProcessReturnRequested);
  }

  Future<void> _onProcessReturnRequested(
    ProcessReturnRequested event,
    Emitter<ReturnState> emit,
  ) async {
    emit(ReturnLoading());
    final result = await processReturnUseCase(ReturnParams(
      businessId: event.businessId,
      originalOrderId: event.originalOrderId,
      returnReason: event.returnReason,
      refundAmount: event.refundAmount,
      refundMethod: event.refundMethod,
      restockItems: event.restockItems,
      performedByUserId: event.performedByUserId,
      items: event.items,
      notes: event.notes,
    ));

    result.fold(
      (failure) => emit(ReturnFailure(failure.message)),
      (returnId) => emit(ReturnSuccess(returnId)),
    );
  }
}
