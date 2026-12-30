// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import '../../data/models/child_profile.dart';
import '../../data/models/learning_progress.dart';
import '../../data/models/lesson_item.dart';
import '../../data/seed/curriculum_seed.dart';
import '../../core/utils/star_rating.dart';

/// Explainable, lightweight, offline adaptive learning engine
/// (Report Sec. 3.3.1, 3.7.1 & Technical Paper III.B).
class AdaptiveEngine {
  AdaptiveEngine._();

  /// Picks the child's next recommended "Daily Task" lesson:
  /// 1. Priority: Guardian-assigned tasks below four-star mastery.
  /// 2. Items flagged `needsSupport` so gentle hints reinforce mastery.
  /// 3. First untouched item across Lines → Shapes → Alphabets → Numbers.
  /// 4. First item below four stars for mastery polish.
  static LessonItem recommendNextLesson(
    ChildProfile profile,
    Map<String, LearningProgress> progressMap,
  ) {
    // 1. Guardian pinned tasks
    for (final taskKey in profile.assignedTaskKeys) {
      final item = CurriculumSeed.findByKey(taskKey);
      if (item == null) continue;
      final prog = progressMap[taskKey];
      if (prog == null || prog.bestStars < StarRating.masteryThreshold) {
        return item;
      }
    }

    // 2. Struggling items needing gentle reinforcement
    for (final item in CurriculumSeed.allTraceable()) {
      final prog = progressMap[item.key];
      if (prog != null &&
          prog.needsSupport &&
          prog.bestStars < StarRating.masteryThreshold) {
        return item;
      }
    }

    // 3. Natural developmental sequence: pre-writing lines -> shapes -> letters -> numbers
    final ordered = <LessonItem>[
      ...CurriculumSeed.lines,
      ...CurriculumSeed.shapes,
      ...CurriculumSeed.alphabets,
      ...CurriculumSeed.numbers,
    ];
    for (final item in ordered) {
      if (!progressMap.containsKey(item.key)) return item;
    }

    // 4. Mastery polish
    for (final item in ordered) {
      final prog = progressMap[item.key];
      if (prog != null && prog.bestStars < StarRating.masteryThreshold) {
        return item;
      }
    }

    return CurriculumSeed.alphabets.first;
  }

  /// Determines Memory Card Game pair count dynamically from child mastery.
  static int recommendedMemoryPairs(Map<String, LearningProgress> progressMap) {
    final completed = progressMap.values
        .where((p) => p.bestStars >= StarRating.masteryThreshold)
        .length;
    if (completed >= 12) return 6; // 3×4 grid
    if (completed >= 4) return 4; // 2×4 grid
    return 2; // 2×2 gentle starter grid
  }

  /// Flags whether an item should show gentle extra visual support & hint.
  static bool needsExtraGuidance(LearningProgress? progress) {
    if (progress == null) return true;
    return progress.needsSupport ||
        progress.bestStars < StarRating.extraGuidanceThreshold;
  }

  /// Lists up to 5 items where the guardian may want to offer extra practice.
  static List<LearningProgress> itemsNeedingSupport(
    Map<String, LearningProgress> progressMap,
  ) {
    final list = progressMap.values
        .where((p) =>
            p.needsSupport ||
            (p.attemptsCount >= 2 &&
                p.bestStars < StarRating.extraGuidanceThreshold))
        .toList();
    list.sort((a, b) => a.bestStars.compareTo(b.bestStars));
    return list.take(5).toList(growable: false);
  }
}
