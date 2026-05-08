import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginWithPinUseCase implements UseCase<User, LoginWithPinParams> {
  final AuthRepository repository;

  LoginWithPinUseCase(this.repository);

  @override
  Future<Either<Failure, User>> call(LoginWithPinParams params) async {
    return await repository.loginWithPin(pin: params.pin);
  }
}

class LoginWithPinParams {
  final String pin;

  const LoginWithPinParams({required this.pin});
}
