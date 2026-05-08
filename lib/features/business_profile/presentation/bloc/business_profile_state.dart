import 'package:equatable/equatable.dart';
import '../../domain/entities/business_profile.dart';

abstract class BusinessProfileState extends Equatable {
  const BusinessProfileState();
  @override
  List<Object?> get props => [];
}

class BusinessProfileInitial extends BusinessProfileState {}
class BusinessProfileLoading extends BusinessProfileState {}

class BusinessProfileLoaded extends BusinessProfileState {
  final BusinessProfile? profile;
  const BusinessProfileLoaded(this.profile);
  @override
  List<Object?> get props => [profile];
}

class BusinessProfileSuccess extends BusinessProfileState {}

class BusinessProfileFailure extends BusinessProfileState {
  final String message;
  const BusinessProfileFailure(this.message);
  @override
  List<Object?> get props => [message];
}
