// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:sqflite/sqflite.dart';

import '../models/child_profile.dart';
import '../models/learning_progress.dart';
import '../models/schedule_and_badge.dart';
import 'app_database.dart';

/// Local SQLite DAO covering child profiles, progress, attempts, badges,
/// daily schedules, and screen-time session summaries.
class LocalLearningDao {
  const LocalLearningDao();

  Future<Database> get _db => AppDatabase.instance.database;

  // ---------------- CHILD PROFILES ----------------

  Future<List<ChildProfile>> listChildren(String ownerUid) async {
    final db = await _db;
    final rows = await db.query(
      'children',
      where: 'owner_uid = ?',
      whereArgs: <Object?>[ownerUid],
      orderBy: 'created_at ASC',
    );
    return rows.map(ChildProfile.fromSqlMap).toList(growable: false);
  }

  Future<void> upsertChild(ChildProfile profile) async {
    final db = await _db;
    await db.insert(
      'children',
      profile.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteChild(String childId) async {
    final db = await _db;
    await db.delete(
      'children',
      where: 'id = ?',
      whereArgs: <Object?>[childId],
    );
  }

  // ---------------- PROGRESS & ATTEMPTS ----------------

  Future<Map<String, LearningProgress>> loadProgressMap(String childId) async {
    final db = await _db;
    final rows = await db.query(
      'progress',
      where: 'child_id = ?',
      whereArgs: <Object?>[childId],
    );
    final map = <String, LearningProgress>{};
    for (final row in rows) {
      final item = LearningProgress.fromSqlMap(row);
      map[item.itemKey] = item;
    }
    return map;
  }

  Future<void> upsertProgress(LearningProgress progress) async {
    final db = await _db;
    await db.insert(
      'progress',
      progress.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertAttempt(LearningAttempt attempt) async {
    final db = await _db;
    await db.insert(
      'attempts',
      attempt.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<LearningAttempt>> recentAttempts(
    String childId, {
    int limit = 25,
  }) async {
    final db = await _db;
    final rows = await db.query(
      'attempts',
      where: 'child_id = ?',
      whereArgs: <Object?>[childId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return rows.map(LearningAttempt.fromSqlMap).toList(growable: false);
  }

  Future<int> countAttempts(String childId) async {
    final db = await _db;
    final res = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM attempts WHERE child_id = ?',
      <Object?>[childId],
    );
    return Sqflite.firstIntValue(res) ?? 0;
  }

  // ---------------- BADGES ----------------

  Future<List<UnlockedBadge>> listBadges(String childId) async {
    final db = await _db;
    final rows = await db.query(
      'badges',
      where: 'child_id = ?',
      whereArgs: <Object?>[childId],
      orderBy: 'unlocked_at DESC',
    );
    return rows.map(UnlockedBadge.fromSqlMap).toList(growable: false);
  }

  Future<void> insertBadge(UnlockedBadge badge) async {
    final db = await _db;
    await db.insert(
      'badges',
      badge.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // ---------------- SCHEDULES ----------------

  Future<List<LearningSchedule>> listSchedules(String childId) async {
    final db = await _db;
    final rows = await db.query(
      'schedules',
      where: 'child_id = ?',
      whereArgs: <Object?>[childId],
      orderBy: 'hour ASC, minute ASC',
    );
    return rows.map(LearningSchedule.fromSqlMap).toList(growable: false);
  }

  Future<void> upsertSchedule(LearningSchedule schedule) async {
    final db = await _db;
    await db.insert(
      'schedules',
      schedule.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteSchedule(String scheduleId) async {
    final db = await _db;
    await db.delete(
      'schedules',
      where: 'id = ?',
      whereArgs: <Object?>[scheduleId],
    );
  }

  // ---------------- DAILY SESSIONS ----------------

  Future<DailySessionSummary?> getSession(String childId, String dateKey) async {
    final db = await _db;
    final rows = await db.query(
      'sessions',
      where: 'child_id = ? AND date_key = ?',
      whereArgs: <Object?>[childId, dateKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DailySessionSummary.fromSqlMap(rows.first);
  }

  Future<List<DailySessionSummary>> recentSessions(
    String childId, {
    int limit = 7,
  }) async {
    final db = await _db;
    final rows = await db.query(
      'sessions',
      where: 'child_id = ?',
      whereArgs: <Object?>[childId],
      orderBy: 'date_key DESC',
      limit: limit,
    );
    return rows.map(DailySessionSummary.fromSqlMap).toList(growable: false);
  }

  Future<void> upsertSession(DailySessionSummary summary) async {
    final db = await _db;
    await db.insert(
      'sessions',
      summary.toSqlMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>> exportChildReport(ChildProfile profile) async {
    final progress = await loadProgressMap(profile.id);
    final attempts = await recentAttempts(profile.id, limit: 100);
    final badges = await listBadges(profile.id);
    final sessions = await recentSessions(profile.id, limit: 30);
    final schedules = await listSchedules(profile.id);
    return <String, dynamic>{
      'exportedAt': DateTime.now().toIso8601String(),
      'child': <String, dynamic>{
        'name': profile.name,
        'ageYears': profile.ageYears,
        'streakCount': profile.streakCount,
        'totalStars': profile.totalStars,
        'totalSessions': profile.totalSessions,
        'sensoryProfile': profile.sensoryProfile.toMap(),
      },
      'progressCount': progress.length,
      'progress': progress.values.map((e) => e.toFirestoreMap()).toList(),
      'recentAttemptsCount': attempts.length,
      'unlockedBadges': badges.map((e) => e.badgeId).toList(),
      'schedules': schedules.map((e) => e.toFirestoreMap()).toList(),
      'sessions': sessions.map((e) => e.toFirestoreMap()).toList(),
    };
  }
}
