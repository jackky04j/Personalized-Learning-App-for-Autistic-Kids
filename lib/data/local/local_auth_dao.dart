// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:sqflite/sqflite.dart';

import '../../core/utils/security_utils.dart';
import '../models/account_model.dart';
import 'app_database.dart';

/// Local SQLite Data Access Object for guardian accounts & authentication.
class LocalAuthDao {
  const LocalAuthDao();

  Future<Database> get _db => AppDatabase.instance.database;

  Future<AccountModel?> getByUid(String uid) async {
    final db = await _db;
    final rows = await db.query(
      'accounts',
      where: 'uid = ?',
      whereArgs: <Object?>[uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AccountModel.fromSqlMap(rows.first);
  }

  Future<AccountModel?> getByEmail(String email) async {
    final db = await _db;
    final rows = await db.query(
      'accounts',
      where: 'email = ?',
      whereArgs: <Object?>[email.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AccountModel.fromSqlMap(rows.first);
  }

  Future<AccountModel> register({
    required String displayName,
    required String email,
    required String password,
    required UserRole role,
    String? forcedUid,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await getByEmail(normalizedEmail);
    if (existing != null) {
      throw StateError('An account with this email already exists.');
    }

    final salt = SecurityUtils.generateSalt();
    final hash = SecurityUtils.hashPassword(password, salt);
    final now = DateTime.now();
    final account = AccountModel(
      uid: forcedUid ?? SecurityUtils.generateId('acc'),
      displayName: displayName.trim(),
      email: normalizedEmail,
      role: role,
      passwordHash: hash,
      passwordSalt: salt,
      createdAt: now,
      updatedAt: now,
    );

    final db = await _db;
    await db.insert(
      'accounts',
      account.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return account;
  }

  Future<AccountModel> login({
    required String email,
    required String password,
  }) async {
    final account = await getByEmail(email);
    if (account == null ||
        account.passwordHash == null ||
        account.passwordSalt == null) {
      throw StateError('No account found with this email.');
    }
    final valid = SecurityUtils.verifyPassword(
      password,
      account.passwordSalt!,
      account.passwordHash!,
    );
    if (!valid) {
      throw StateError('Incorrect password. Please try again.');
    }
    return account;
  }

  Future<AccountModel> upsertRemoteAccount(AccountModel account) async {
    final db = await _db;
    await db.insert(
      'accounts',
      account.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return account;
  }

  Future<AccountModel> getOrCreateGuest() async {
    const guestUid = 'local_guest_demo';
    final existing = await getByUid(guestUid);
    if (existing != null) return existing;
    final now = DateTime.now();
    final guest = AccountModel(
      uid: guestUid,
      displayName: 'Demo Guardian',
      email: 'demo@pippo.local',
      role: UserRole.parent,
      isGuest: true,
      createdAt: now,
      updatedAt: now,
    );
    final db = await _db;
    await db.insert(
      'accounts',
      guest.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    return guest;
  }

  Future<void> updateAccount(AccountModel account) async {
    final db = await _db;
    await db.update(
      'accounts',
      account.toSqlMap(),
      where: 'uid = ?',
      whereArgs: <Object?>[account.uid],
    );
  }
}
