// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import '../../core/utils/date_utils_x.dart';
import '../../data/models/learning_progress.dart';

/// Deterministic streak & milestone badge engine (Report Sec. 3.3.3).
class GamificationEngine {
  GamificationEngine._();

  /// Computes updated daily streak count from the child's previous active date.
  static int computeNextStreak({
    required int currentStreak,
    required String lastActiveDate,
    String? todayKey,
  }) {
    final today = todayKey ?? DateUtilsX.todayKey();
    if (lastActiveDate.isEmpty) return 1;
    final delta = DateUtilsX.daysBetweenKeys(lastActiveDate, today);
    if (delta == 0) return currentStreak == 0 ? 1 : currentStreak;
    if (delta == 1) return currentStreak + 1;
    return 1;
  }

  /// Evaluates all newly unlocked badge IDs from current stats.
  static List<String> evaluateNewBadges({
    required Set<String> alreadyUnlocked,
    required Map<String, LearningProgress> progressMap,
    required int totalStars,
    required int streakCount,
    required int totalAttempts,
    required bool calmBreakUsed,
  }) {
    final unlocked = <String>[];

    void check(String badgeId, bool condition) {
      if (condition && !alreadyUnlocked.contains(badgeId)) {
        unlocked.add(badgeId);
      }
    }

    final alphabetCount = progressMap.values
        .where((p) => p.module == 'alphabets' && p.attemptsCount > 0)
        .length;
    final numberCount = progressMap.values
        .where((p) => p.module == 'numbers' && p.attemptsCount > 0)
        .length;
    final shapeCount = progressMap.values
        .where((p) => p.module == 'shapes' && p.attemptsCount > 0)
        .length;

    check('first_trace', totalAttempts >= 1);
    check('five_traces', totalAttempts >= 5);
    check('three_day_streak', streakCount >= 3);
    check('star_collector', totalStars >= 25);
    check('alphabet_explorer', alphabetCount >= 5);
    check('number_buddy', numberCount >= 5);
    check('shape_master', shapeCount >= 3);
    check('calm_breather', calmBreakUsed);

    return unlocked;
  }
}
