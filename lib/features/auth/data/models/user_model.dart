import '../../../../core/constants/db_constants.dart';
import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    super.displayName,
    super.avatarPath,
    super.pin,
    super.isLoggedIn,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json[DbConstants.id] as String,
      email: json[DbConstants.email] as String,
      displayName: json[DbConstants.displayName] as String?,
      avatarPath: json[DbConstants.avatarPath] as String?,
      pin: json[DbConstants.pin] as String?,
      isLoggedIn: (json[DbConstants.isLoggedIn] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      DbConstants.id: id,
      DbConstants.email: email,
      DbConstants.displayName: displayName,
      DbConstants.avatarPath: avatarPath,
      DbConstants.pin: pin,
      DbConstants.isLoggedIn: isLoggedIn ? 1 : 0,
    };
  }

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      displayName: user.displayName,
      avatarPath: user.avatarPath,
      pin: user.pin,
      isLoggedIn: user.isLoggedIn,
    );
  }
}
