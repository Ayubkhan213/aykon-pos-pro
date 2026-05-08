import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, User>> signup({
    required String email,
    required String password,
    required String displayName,
    String? pin,
    String? avatarPath,
  });

  Future<Either<Failure, User>> loginWithPin({required String pin});

  Future<Either<Failure, User?>> checkSession();

  Future<Either<Failure, void>> logout();
  Future<Either<Failure, User>> updateUser(User user);
}
