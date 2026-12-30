// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter_test/flutter_test.dart';
import 'package:pippo_learn/core/utils/star_rating.dart';
import 'package:pippo_learn/core/utils/security_utils.dart';
import 'package:pippo_learn/data/models/child_profile.dart';
import 'package:pippo_learn/data/models/learning_progress.dart';
import 'package:pippo_learn/data/models/sensory_profile.dart';
import 'package:pippo_learn/domain/adaptive/adaptive_engine.dart';
import 'package:pippo_learn/domain/gamification/gamification_engine.dart';

void main() {
  group('GamificationEngine', () {
    test('computes streaks correctly across consecutive and missed days', () {
      expect(
        GamificationEngine.computeNextStreak(
          currentStreak: 0,
          lastActiveDate: '',
          todayKey: '2026-12-28',
        ),
        1,
      );
      expect(
        GamificationEngine.computeNextStreak(
          currentStreak: 3,
          lastActiveDate: '2026-12-27',
          todayKey: '2026-12-28',
        ),
        4,
      );
      expect(
        GamificationEngine.computeNextStreak(
          currentStreak: 5,
          lastActiveDate: '2026-12-28',
          todayKey: '2026-12-28',
        ),
        5,
      );
      expect(
        GamificationEngine.computeNextStreak(
          currentStreak: 5,
          lastActiveDate: '2026-12-20',
          todayKey: '2026-12-28',
        ),
        1,
      );
    });

    test('unlocks milestone badges at report thresholds', () {
      final prog = <String, LearningProgress>{
        'alphabet_A': LearningProgress(
          childId: 'c1',
          itemKey: 'alphabet_A',
          module: 'alphabets',
          bestStars: 3,
          attemptsCount: 1,
          bestAccuracyPx: 2.5,
          lastAccuracyPx: 2.5,
          completedStages: StageBits.all,
          needsSupport: false,
          updatedAt: DateTime(2026),
        ),
      };
      final newlyUnlocked = GamificationEngine.evaluateNewBadges(
        alreadyUnlocked: <String>{},
        progressMap: prog,
        totalStars: 25,
        streakCount: 3,
        totalAttempts: 5,
        calmBreakUsed: true,
      );
      expect(
        newlyUnlocked,
        containsAll(<String>[
          'first_trace',
          'five_traces',
          'three_day_streak',
          'star_collector',
          'calm_breather',
        ]),
      );
    });
  });

  group('AdaptiveEngine', () {
    test('prioritizes guardian-assigned unmastered tasks first', () {
      final child = ChildProfile(
        id: 'c1',
        ownerUid: 'u1',
        name: 'Aarav',
        ageYears: 5,
        avatarColorHex: '#4A90D9',
        sensoryProfile: const SensoryProfile(),
        assignedTaskKeys: const <String>['alphabet_M'],
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );
      final rec = AdaptiveEngine.recommendNextLesson(child, const {});
      expect(rec.key, 'alphabet_M');
    });

    test('memory game pair count adapts with mastery', () {
      expect(AdaptiveEngine.recommendedMemoryPairs(const {}), 2);
      final map = <String, LearningProgress>{
        for (var i = 0; i < 5; i++)
          'item_$i': LearningProgress(
            childId: 'c1',
            itemKey: 'item_$i',
            module: 'alphabets',
            bestStars: 4,
            attemptsCount: 1,
            bestAccuracyPx: 10,
            lastAccuracyPx: 10,
            completedStages: StageBits.guidedTrace,
            needsSupport: false,
            updatedAt: DateTime(2026),
          ),
      };
      expect(AdaptiveEngine.recommendedMemoryPairs(map), 4);
    });
  });

  group('StarRating', () {
    test('maps errors and correct answers into the one-to-five range', () {
      expect(StarRating.forErrors(0), 5);
      expect(StarRating.forErrors(4), 1);
      expect(StarRating.forErrors(10), 1);
      expect(StarRating.forCorrectAnswers(5, 5), 5);
      expect(StarRating.forCorrectAnswers(3, 5), 3);
      expect(StarRating.forCorrectAnswers(0, 5), 1);
      expect(StarRating.forCorrectAnswers(0, 0), 1);
    });
  });

  group('SecurityUtils', () {
    test('salted SHA-256 verification succeeds for correct password only', () {
      final salt = SecurityUtils.generateSalt();
      final hash = SecurityUtils.hashPassword('CalmLearning123', salt);
      expect(
          SecurityUtils.verifyPassword('CalmLearning123', salt, hash), isTrue);
      expect(
          SecurityUtils.verifyPassword('WrongPassword', salt, hash), isFalse);
    });
  });
}
