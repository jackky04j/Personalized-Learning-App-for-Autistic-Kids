// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import '../../core/utils/star_rating.dart';

/// Bitmask flags for the 4-Stage Hierarchical Learning Progress Model
/// (Presentation Slide 4 & Technical Paper Fig. 5).
class StageBits {
  StageBits._();

  static const int recognize = 1 << 0; // 1
  static const int guidedTrace = 1 << 1; // 2
  static const int freehand = 1 << 2; // 4
  static const int match = 1 << 3; // 8
  static const int all = recognize | guidedTrace | freehand | match; // 15
}

/// Aggregated best progress for a single curriculum item per child.
class LearningProgress {
  const LearningProgress({
    required this.childId,
    required this.itemKey,
    required this.module,
    required this.bestStars,
    required this.attemptsCount,
    required this.bestAccuracyPx,
    required this.lastAccuracyPx,
    required this.completedStages,
    required this.needsSupport,
    required this.updatedAt,
  });

  final String childId;
  final String itemKey;
  final String module;
  final int bestStars;
  final int attemptsCount;
  final double bestAccuracyPx;
  final double lastAccuracyPx;
  final int completedStages;
  final bool needsSupport;
  final DateTime updatedAt;

  bool hasStage(int bit) => (completedStages & bit) != 0;

  Map<String, Object?> toSqlMap() => <String, Object?>{
        'child_id': childId,
        'item_key': itemKey,
        'module': module,
        'best_stars': bestStars,
        'attempts_count': attemptsCount,
        'best_accuracy_px': bestAccuracyPx,
        'last_accuracy_px': lastAccuracyPx,
        'completed_stages': completedStages,
        'needs_support': needsSupport ? 1 : 0,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory LearningProgress.fromSqlMap(Map<String, Object?> map) {
    return LearningProgress(
      childId: map['child_id'] as String,
      itemKey: map['item_key'] as String,
      module: map['module'] as String,
      bestStars: (map['best_stars'] as int? ?? 0).clamp(0, StarRating.maxStars),
      attemptsCount: map['attempts_count'] as int? ?? 0,
      bestAccuracyPx: (map['best_accuracy_px'] as num?)?.toDouble() ?? 0.0,
      lastAccuracyPx: (map['last_accuracy_px'] as num?)?.toDouble() ?? 0.0,
      completedStages: (map['completed_stages'] as int? ?? 0).clamp(0, 15),
      needsSupport: (map['needs_support'] as int? ?? 0) == 1,
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestoreMap() => <String, dynamic>{
        'itemKey': itemKey,
        'module': module,
        'bestStars': bestStars.clamp(0, StarRating.maxStars),
        'attemptsCount': attemptsCount,
        'bestAccuracyPx': bestAccuracyPx,
        'lastAccuracyPx': lastAccuracyPx,
        'completedStages': completedStages.clamp(0, 15),
        'needsSupport': needsSupport,
        'updatedAt': updatedAt,
      };
}

/// Append-only telemetry record for every learning/tracing/game/calm attempt.
class LearningAttempt {
  const LearningAttempt({
    required this.id,
    required this.childId,
    required this.itemKey,
    required this.module,
    required this.stage,
    required this.stars,
    required this.avgDeviationPx,
    required this.coverageRatio,
    required this.durationMs,
    required this.timestamp,
  });

  final String id;
  final String childId;
  final String itemKey;
  final String module;
  final String stage;
  final int stars;
  final double avgDeviationPx;
  final double coverageRatio;
  final int durationMs;
  final DateTime timestamp;

  Map<String, Object?> toSqlMap() => <String, Object?>{
        'id': id,
        'child_id': childId,
        'item_key': itemKey,
        'module': module,
        'stage': stage,
        'stars': stars,
        'avg_deviation_px': avgDeviationPx,
        'coverage_ratio': coverageRatio,
        'duration_ms': durationMs,
        'timestamp': timestamp.toIso8601String(),
      };

  factory LearningAttempt.fromSqlMap(Map<String, Object?> map) {
    return LearningAttempt(
      id: map['id'] as String,
      childId: map['child_id'] as String,
      itemKey: map['item_key'] as String,
      module: map['module'] as String,
      stage: map['stage'] as String,
      stars: (map['stars'] as int? ?? 1).clamp(1, StarRating.maxStars),
      avgDeviationPx: (map['avg_deviation_px'] as num?)?.toDouble() ?? 0.0,
      coverageRatio:
          ((map['coverage_ratio'] as num?)?.toDouble() ?? 0.0).clamp(0.0, 1.0),
      durationMs: map['duration_ms'] as int? ?? 0,
      timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestoreMap() => <String, dynamic>{
        'itemKey': itemKey,
        'module': module,
        'stage': stage,
        'stars': stars.clamp(1, StarRating.maxStars),
        'avgDeviationPx': avgDeviationPx,
        'coverageRatio': coverageRatio.clamp(0.0, 1.0),
        'durationMs': durationMs.clamp(0, 3600000),
        'timestamp': timestamp,
      };
}
