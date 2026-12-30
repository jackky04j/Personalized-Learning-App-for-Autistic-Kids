// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:convert';

/// Daily learning schedule & reminder rule configured by guardians.
class LearningSchedule {
  const LearningSchedule({
    required this.id,
    required this.childId,
    required this.title,
    required this.module,
    required this.hour,
    required this.minute,
    required this.daysOfWeek,
    required this.enabled,
    required this.updatedAt,
  });

  final String id;
  final String childId;
  final String title;
  final String module;
  final int hour;
  final int minute;
  final List<int> daysOfWeek; // 1 = Mon .. 7 = Sun
  final bool enabled;
  final DateTime updatedAt;

  LearningSchedule copyWith({
    String? title,
    String? module,
    int? hour,
    int? minute,
    List<int>? daysOfWeek,
    bool? enabled,
    DateTime? updatedAt,
  }) {
    return LearningSchedule(
      id: id,
      childId: childId,
      title: title ?? this.title,
      module: module ?? this.module,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      enabled: enabled ?? this.enabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toSqlMap() => <String, Object?>{
        'id': id,
        'child_id': childId,
        'title': title,
        'module': module,
        'hour': hour,
        'minute': minute,
        'days_json': jsonEncode(daysOfWeek),
        'enabled': enabled ? 1 : 0,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory LearningSchedule.fromSqlMap(Map<String, Object?> map) {
    final daysRaw = map['days_json'] as String? ?? '[1,2,3,4,5]';
    final days = ((jsonDecode(daysRaw) as List<dynamic>?) ?? <dynamic>[])
        .map((e) => (e as num).toInt())
        .toList(growable: false);
    return LearningSchedule(
      id: map['id'] as String,
      childId: map['child_id'] as String,
      title: map['title'] as String? ?? 'Daily Learning',
      module: map['module'] as String? ?? 'alphabets',
      hour: (map['hour'] as int? ?? 17).clamp(0, 23),
      minute: (map['minute'] as int? ?? 0).clamp(0, 59),
      daysOfWeek: days,
      enabled: (map['enabled'] as int? ?? 1) == 1,
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestoreMap() => <String, dynamic>{
        'id': id,
        'title': title,
        'module': module,
        'hour': hour,
        'minute': minute,
        'daysOfWeek': daysOfWeek.take(7).toList(),
        'enabled': enabled,
        'updatedAt': updatedAt,
      };
}

/// Daily usage summary supporting balanced screen-time monitoring (Paper V.III).
class DailySessionSummary {
  const DailySessionSummary({
    required this.childId,
    required this.dateKey,
    required this.durationSeconds,
    required this.lessonsCompleted,
    required this.calmBreaksTaken,
    required this.updatedAt,
  });

  final String childId;
  final String dateKey;
  final int durationSeconds;
  final int lessonsCompleted;
  final int calmBreaksTaken;
  final DateTime updatedAt;

  Map<String, Object?> toSqlMap() => <String, Object?>{
        'child_id': childId,
        'date_key': dateKey,
        'duration_seconds': durationSeconds,
        'lessons_completed': lessonsCompleted,
        'calm_breaks_taken': calmBreaksTaken,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory DailySessionSummary.fromSqlMap(Map<String, Object?> map) {
    return DailySessionSummary(
      childId: map['child_id'] as String,
      dateKey: map['date_key'] as String,
      durationSeconds: map['duration_seconds'] as int? ?? 0,
      lessonsCompleted: map['lessons_completed'] as int? ?? 0,
      calmBreaksTaken: map['calm_breaks_taken'] as int? ?? 0,
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestoreMap() => <String, dynamic>{
        'dateKey': dateKey,
        'durationSeconds': durationSeconds,
        'lessonsCompleted': lessonsCompleted,
        'calmBreaksTaken': calmBreaksTaken,
        'updatedAt': updatedAt,
      };
}

/// Unlockable achievement badge model (Report Sec. 3.3.3).
class BadgeDefinition {
  const BadgeDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.colorHex,
  });

  final String id;
  final String title;
  final String description;
  final String iconName;
  final String colorHex;
}

class UnlockedBadge {
  const UnlockedBadge({
    required this.childId,
    required this.badgeId,
    required this.unlockedAt,
  });

  final String childId;
  final String badgeId;
  final DateTime unlockedAt;

  Map<String, Object?> toSqlMap() => <String, Object?>{
        'child_id': childId,
        'badge_id': badgeId,
        'unlocked_at': unlockedAt.toIso8601String(),
      };

  factory UnlockedBadge.fromSqlMap(Map<String, Object?> map) {
    return UnlockedBadge(
      childId: map['child_id'] as String,
      badgeId: map['badge_id'] as String,
      unlockedAt: DateTime.tryParse(map['unlocked_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestoreMap() => <String, dynamic>{
        'badgeId': badgeId,
        'unlockedAt': unlockedAt,
      };
}
