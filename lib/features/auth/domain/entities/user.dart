import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String? displayName;
  final String? avatarPath;
  final String? pin;
  final bool isLoggedIn;

  const User({
    required this.id,
    required this.email,
    this.displayName,
    this.avatarPath,
    this.pin,
    this.isLoggedIn = false,
  });

  @override
  List<Object?> get props => [id, email, displayName, avatarPath, isLoggedIn];
}
