import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/business_repository.dart';
import 'business_profile_event.dart';
import 'business_profile_state.dart';

class BusinessProfileBloc extends Bloc<BusinessProfileEvent, BusinessProfileState> {
  final BusinessRepository repository;

  BusinessProfileBloc({required this.repository}) : super(BusinessProfileInitial()) {
    on<LoadBusinessProfile>(_onLoadBusinessProfile);
    on<SaveBusinessProfile>(_onSaveBusinessProfile);
  }

  Future<void> _onLoadBusinessProfile(
    LoadBusinessProfile event,
    Emitter<BusinessProfileState> emit,
  ) async {
    emit(BusinessProfileLoading());
    final result = await repository.getProfile(event.userId);
    result.fold(
      (failure) => emit(BusinessProfileFailure(failure.message)),
      (profile) => emit(BusinessProfileLoaded(profile)),
    );
  }

  Future<void> _onSaveBusinessProfile(
    SaveBusinessProfile event,
    Emitter<BusinessProfileState> emit,
  ) async {
    emit(BusinessProfileLoading());
    final result = await repository.saveProfile(event.profile);
    result.fold(
      (failure) => emit(BusinessProfileFailure(failure.message)),
      (_) => emit(BusinessProfileLoaded(event.profile)),
    );
  }
}
