import 'dart:convert';
import 'dart:math';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/sqlite_helper.dart';
import '../../../../core/constants/db_constants.dart';
import '../models/user_model.dart';
import '../../../../core/error/exceptions.dart';

abstract class AuthLocalDataSource {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> signup({
    required String email,
    required String password,
    required String displayName,
    String? pin,
    String? avatarPath,
  });
  Future<UserModel> loginWithPin({required String pin});
  Future<UserModel?> checkSession();
  Future<void> logout();
  Future<UserModel> updateUser(UserModel user);
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SqliteHelper sqliteHelper;
  final _uuid = const Uuid();

  AuthLocalDataSourceImpl(this.sqliteHelper);

  Future<Database> get _db async => sqliteHelper.database;

  @override
  Future<UserModel> login({required String email, required String password}) async {
    final db = await _db;
    
    // In a real app, you'd verify the password hash. 
    // Here we assume password matches for demonstration.
    final List<Map<String, dynamic>> maps = await db.query(
      DbConstants.usersTable,
      where: '${DbConstants.email} = ? AND ${DbConstants.passwordHash} = ?',
      whereArgs: [email, password],
    );

    if (maps.isEmpty) {
      throw AuthException('Invalid email or password');
    }

    final user = UserModel.fromJson(maps.first);
    await _createSession(user.id);
    return user;
  }

  @override
  Future<UserModel> loginWithPin({required String pin}) async {
    final db = await _db;
    
    final List<Map<String, dynamic>> maps = await db.query(
      DbConstants.usersTable,
      where: '${DbConstants.pinHash} = ?',
      whereArgs: [pin],
    );

    if (maps.isEmpty) {
      throw AuthException('Invalid PIN');
    }

    final user = UserModel.fromJson(maps.first);
    await _createSession(user.id);
    return user;
  }

  @override
  Future<UserModel> signup({
    required String email,
    required String password,
    required String displayName,
    String? pin,
    String? avatarPath,
  }) async {
    final db = await _db;
    final now = DateTime.now().toIso8601String();
    final userId = _uuid.v4();

    final userMap = {
      DbConstants.id: userId,
      DbConstants.email: email,
      DbConstants.displayName: displayName,
      DbConstants.avatarPath: avatarPath,
      DbConstants.passwordHash: password, 
      DbConstants.pinHash: pin,
      DbConstants.isLoggedIn: 1,
      DbConstants.createdAt: now,
      DbConstants.updatedAt: now,
    };

    // Check if email already exists
    final List<Map<String, dynamic>> existingUser = await db.query(
      DbConstants.usersTable,
      where: '${DbConstants.email} = ?',
      whereArgs: [email],
    );

    if (existingUser.isNotEmpty) {
      throw AuthException('Email already exists');
    }

    await db.insert(DbConstants.usersTable, userMap);
    
    await _createSession(userId);
    
    return UserModel.fromJson(userMap);
  }

  @override
  Future<UserModel?> checkSession() async {
    final db = await _db;
    final rows = await db.query(
      DbConstants.sessionsTable,
      orderBy: '${DbConstants.createdAt} DESC',
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final row = rows.first;
    final expiresAt = DateTime.parse(row[DbConstants.expiresAt] as String);

    if (DateTime.now().isAfter(expiresAt)) {
      await db.delete(
        DbConstants.sessionsTable,
        where: '${DbConstants.id} = ?',
        whereArgs: [row[DbConstants.id]],
      );
      return null;
    }

    final userId = row[DbConstants.userId] as String;
    final userRows = await db.query(
      DbConstants.usersTable,
      where: '${DbConstants.id} = ?',
      whereArgs: [userId],
    );

    if (userRows.isEmpty) return null;

    return UserModel.fromJson(userRows.first);
  }

  @override
  Future<void> logout() async {
    final db = await _db;
    await db.delete(DbConstants.sessionsTable);
    await db.update(
      DbConstants.usersTable,
      {DbConstants.isLoggedIn: 0},
    );
  }

  @override
  Future<UserModel> updateUser(UserModel user) async {
    final db = await _db;
    final now = DateTime.now().toIso8601String();
    
    final map = user.toJson();
    map[DbConstants.updatedAt] = now;

    await db.update(
      DbConstants.usersTable,
      map,
      where: '${DbConstants.id} = ?',
      whereArgs: [user.id],
    );

    return user;
  }

  Future<void> _createSession(String userId) async {
    final db = await _db;
    final token = base64UrlEncode(List<int>.generate(32, (_) => Random.secure().nextInt(256)));
    final now = DateTime.now();
    final expires = now.add(const Duration(days: 30));

    await db.delete(DbConstants.sessionsTable, where: '${DbConstants.userId} = ?', whereArgs: [userId]);

    await db.insert(DbConstants.sessionsTable, {
      DbConstants.userId: userId,
      DbConstants.sessionToken: token,
      DbConstants.lastActiveAt: now.toIso8601String(),
      DbConstants.expiresAt: expires.toIso8601String(),
      DbConstants.createdAt: now.toIso8601String(),
    });
  }
}
