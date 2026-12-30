// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Singleton offline-first SQLite database helper engineered for low-RAM
/// Android devices (small indexes, foreign keys with cascade delete, WAL mode).
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  static const int _dbVersion = 1;
  static const String _dbName = 'pippo_learn.db';

  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null && existing.isOpen) return existing;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final dbPath = p.join(dir, _dbName);
    return openDatabase(
      dbPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE accounts (
            uid TEXT PRIMARY KEY,
            display_name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            role TEXT NOT NULL,
            active_child_id TEXT,
            password_hash TEXT,
            password_salt TEXT,
            is_guest INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE children (
            id TEXT PRIMARY KEY,
            owner_uid TEXT NOT NULL,
            name TEXT NOT NULL,
            age_years INTEGER NOT NULL,
            avatar_color_hex TEXT NOT NULL,
            sensory_json TEXT NOT NULL,
            assigned_tasks_json TEXT NOT NULL DEFAULT '[]',
            streak_count INTEGER NOT NULL DEFAULT 0,
            last_active_date TEXT NOT NULL DEFAULT '',
            total_stars INTEGER NOT NULL DEFAULT 0,
            total_sessions INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (owner_uid) REFERENCES accounts(uid) ON DELETE CASCADE
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_children_owner ON children(owner_uid)',
        );

        await db.execute('''
          CREATE TABLE progress (
            child_id TEXT NOT NULL,
            item_key TEXT NOT NULL,
            module TEXT NOT NULL,
            best_stars INTEGER NOT NULL DEFAULT 0,
            attempts_count INTEGER NOT NULL DEFAULT 0,
            best_accuracy_px REAL NOT NULL DEFAULT 0,
            last_accuracy_px REAL NOT NULL DEFAULT 0,
            completed_stages INTEGER NOT NULL DEFAULT 0,
            needs_support INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL,
            PRIMARY KEY (child_id, item_key),
            FOREIGN KEY (child_id) REFERENCES children(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE attempts (
            id TEXT PRIMARY KEY,
            child_id TEXT NOT NULL,
            item_key TEXT NOT NULL,
            module TEXT NOT NULL,
            stage TEXT NOT NULL,
            stars INTEGER NOT NULL,
            avg_deviation_px REAL NOT NULL,
            coverage_ratio REAL NOT NULL,
            duration_ms INTEGER NOT NULL,
            timestamp TEXT NOT NULL,
            FOREIGN KEY (child_id) REFERENCES children(id) ON DELETE CASCADE
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_attempts_child_time ON attempts(child_id, timestamp DESC)',
        );

        await db.execute('''
          CREATE TABLE badges (
            child_id TEXT NOT NULL,
            badge_id TEXT NOT NULL,
            unlocked_at TEXT NOT NULL,
            PRIMARY KEY (child_id, badge_id),
            FOREIGN KEY (child_id) REFERENCES children(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE schedules (
            id TEXT PRIMARY KEY,
            child_id TEXT NOT NULL,
            title TEXT NOT NULL,
            module TEXT NOT NULL,
            hour INTEGER NOT NULL,
            minute INTEGER NOT NULL,
            days_json TEXT NOT NULL,
            enabled INTEGER NOT NULL DEFAULT 1,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (child_id) REFERENCES children(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE sessions (
            child_id TEXT NOT NULL,
            date_key TEXT NOT NULL,
            duration_seconds INTEGER NOT NULL DEFAULT 0,
            lessons_completed INTEGER NOT NULL DEFAULT 0,
            calm_breaks_taken INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL,
            PRIMARY KEY (child_id, date_key),
            FOREIGN KEY (child_id) REFERENCES children(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
