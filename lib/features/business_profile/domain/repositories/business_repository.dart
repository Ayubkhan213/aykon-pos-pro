import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/business_profile.dart';

abstract class BusinessRepository {
  Future<Either<Failure, BusinessProfile?>> getProfile(String userId);
  Future<Either<Failure, void>> saveProfile(BusinessProfile profile);
}
