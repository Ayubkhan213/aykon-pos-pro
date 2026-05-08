import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthPinLoginRequested extends AuthEvent {
  final String pin;

  const AuthPinLoginRequested({required this.pin});

  @override
  List<Object?> get props => [pin];
}

class AuthSignupRequested extends AuthEvent {
  final String email;
  final String password;
  final String displayName;
  final String? pin;
  final String? avatarPath;

  const AuthSignupRequested({
    required this.email,
    required this.password,
    required this.displayName,
    this.pin,
    this.avatarPath,
  });

  @override
  List<Object?> get props => [email, password, displayName, pin, avatarPath];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthUpdateUserRequested extends AuthEvent {
  final User user;
  const AuthUpdateUserRequested(this.user);
  @override
  List<Object?> get props => [user];
}
