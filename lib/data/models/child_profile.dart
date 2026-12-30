// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:convert';

import 'sensory_profile.dart';

/// Individual child learner profile linked to a guardian account.
class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.ownerUid,
    required this.name,
    required this.ageYears,
    required this.avatarColorHex,
    required this.sensoryProfile,
    required this.createdAt,
    required this.updatedAt,
    this.assignedTaskKeys = const <String>[],
    this.streakCount = 0,
    this.lastActiveDate = '',
    this.totalStars = 0,
    this.totalSessions = 0,
  });

  final String id;
  final String ownerUid;
  final String name;
  final int ageYears;
  final String avatarColorHex;
  final SensoryProfile sensoryProfile;
  final List<String> assignedTaskKeys;
  final int streakCount;
  final String lastActiveDate;
  final int totalStars;
  final int totalSessions;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChildProfile copyWith({
    String? name,
    int? ageYears,
    String? avatarColorHex,
    SensoryProfile? sensoryProfile,
    List<String>? assignedTaskKeys,
    int? streakCount,
    String? lastActiveDate,
    int? totalStars,
    int? totalSessions,
    DateTime? updatedAt,
  }) {
    return ChildProfile(
      id: id,
      ownerUid: ownerUid,
      name: name ?? this.name,
      ageYears: ageYears ?? this.ageYears,
      avatarColorHex: avatarColorHex ?? this.avatarColorHex,
      sensoryProfile: sensoryProfile ?? this.sensoryProfile,
      assignedTaskKeys: assignedTaskKeys ?? this.assignedTaskKeys,
      streakCount: streakCount ?? this.streakCount,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      totalStars: totalStars ?? this.totalStars,
      totalSessions: totalSessions ?? this.totalSessions,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toSqlMap() => <String, Object?>{
        'id': id,
        'owner_uid': ownerUid,
        'name': name,
        'age_years': ageYears,
        'avatar_color_hex': avatarColorHex,
        'sensory_json': jsonEncode(sensoryProfile.toMap()),
        'assigned_tasks_json': jsonEncode(assignedTaskKeys),
        'streak_count': streakCount,
        'last_active_date': lastActiveDate,
        'total_stars': totalStars,
        'total_sessions': totalSessions,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory ChildProfile.fromSqlMap(Map<String, Object?> map) {
    final sensoryRaw = map['sensory_json'] as String? ?? '{}';
    final tasksRaw = map['assigned_tasks_json'] as String? ?? '[]';
    final sensoryMap = (jsonDecode(sensoryRaw) as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final tasksList = ((jsonDecode(tasksRaw) as List<dynamic>?) ?? <dynamic>[])
        .map((e) => e.toString())
        .toList(growable: false);

    return ChildProfile(
      id: map['id'] as String,
      ownerUid: map['owner_uid'] as String,
      name: map['name'] as String? ?? 'Buddy',
      ageYears: (map['age_years'] as int? ?? 5).clamp(1, 18),
      avatarColorHex: map['avatar_color_hex'] as String? ?? '#4A90D9',
      sensoryProfile: SensoryProfile.fromMap(sensoryMap),
      assignedTaskKeys: tasksList,
      streakCount: map['streak_count'] as int? ?? 0,
      lastActiveDate: map['last_active_date'] as String? ?? '',
      totalStars: map['total_stars'] as int? ?? 0,
      totalSessions: map['total_sessions'] as int? ?? 0,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestoreMap() => <String, dynamic>{
        'id': id,
        'ownerUid': ownerUid,
        'name': name,
        'ageYears': ageYears,
        'avatarColorHex': avatarColorHex,
        'sensoryProfile': sensoryProfile.toMap(),
        'assignedTaskKeys': assignedTaskKeys.take(20).toList(),
        'streakCount': streakCount,
        'lastActiveDate': lastActiveDate,
        'totalStars': totalStars,
        'totalSessions': totalSessions,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}
