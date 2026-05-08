import 'package:equatable/equatable.dart';
import '../../domain/entities/business_profile.dart';

abstract class BusinessProfileEvent extends Equatable {
  const BusinessProfileEvent();
  @override
  List<Object?> get props => [];
}

class LoadBusinessProfile extends BusinessProfileEvent {
  final String userId;
  const LoadBusinessProfile(this.userId);
  @override
  List<Object?> get props => [userId];
}

class SaveBusinessProfile extends BusinessProfileEvent {
  final BusinessProfile profile;
  const SaveBusinessProfile(this.profile);
  @override
  List<Object?> get props => [profile];
}
