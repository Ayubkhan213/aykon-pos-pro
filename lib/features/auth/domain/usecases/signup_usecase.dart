import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignupUseCase implements UseCase<User, SignupParams> {
  final AuthRepository repository;

  SignupUseCase(this.repository);

  @override
  Future<Either<Failure, User>> call(SignupParams params) async {
    return await repository.signup(
      email: params.email,
      password: params.password,
      displayName: params.displayName,
      pin: params.pin,
      avatarPath: params.avatarPath,
    );
  }
}

class SignupParams {
  final String email;
  final String password;
  final String displayName;
  final String? pin;
  final String? avatarPath;

  const SignupParams({
    required this.email,
    required this.password,
    required this.displayName,
    this.pin,
    this.avatarPath,
  });
}
