import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/sqlite_helper.dart';
import '../../../../core/constants/db_constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/business_profile.dart';
import '../../domain/repositories/business_repository.dart';
import '../models/business_profile_model.dart';

class BusinessRepositoryImpl implements BusinessRepository {
  final SqliteHelper sqliteHelper;

  BusinessRepositoryImpl(this.sqliteHelper);

  @override
  Future<Either<Failure, BusinessProfile?>> getProfile(String userId) async {
    try {
      final db = await sqliteHelper.database;
      final maps = await db.query(
        DbConstants.businessProfilesTable,
        where: '${DbConstants.userId} = ?',
        whereArgs: [userId],
      );

      if (maps.isEmpty) return const Right(null);
      return Right(BusinessProfileModel.fromJson(maps.first));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveProfile(BusinessProfile profile) async {
    try {
      final db = await sqliteHelper.database;
      final model = BusinessProfileModel.fromEntity(profile);
      
      await db.insert(
        DbConstants.businessProfilesTable,
        model.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
