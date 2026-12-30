// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pippo_learn/data/models/sensory_profile.dart';
import 'package:pippo_learn/data/seed/curriculum_seed.dart';
import 'package:pippo_learn/data/seed/reference_paths.dart';
import 'package:pippo_learn/domain/tracing/tracing_evaluator.dart';

void main() {
  group('TracingEvaluator — coordinate-based algorithm (Report Sec. 3.4)', () {
    test('exact trace on paperExact mode earns 5 stars', () {
      final ref = ReferencePaths.forKey('line_standing');
      final result = TracingEvaluator.evaluate(
        userStrokes: ref,
        referenceStrokes: ref,
        canvasSize: const Size(300, 300),
        mode: DifficultyMode.paperExact,
      );
      expect(result.stars, 5);
      expect(result.avgDeviationPx, lessThanOrEqualTo(4.0));
      expect(result.coverageRatio, greaterThanOrEqualTo(0.9));
    });

    test('precision tiers award four and three stars', () {
      final ref = ReferencePaths.forKey('line_standing');
      final fourStar = ref
          .map((s) => s.map((p) => Offset(p.dx + 2.0, p.dy)).toList())
          .toList();
      final threeStar = ref
          .map((s) => s.map((p) => Offset(p.dx + 3.0, p.dy)).toList())
          .toList();

      expect(
        TracingEvaluator.evaluate(
          userStrokes: fourStar,
          referenceStrokes: ref,
          canvasSize: const Size(300, 300),
          mode: DifficultyMode.paperExact,
        ).stars,
        4,
      );
      expect(
        TracingEvaluator.evaluate(
          userStrokes: threeStar,
          referenceStrokes: ref,
          canvasSize: const Size(300, 300),
          mode: DifficultyMode.paperExact,
        ).stars,
        3,
      );
    });

    test('moderate deviation (12 px) closes report gap and earns 2 stars', () {
      final ref = ReferencePaths.forKey('line_standing');
      final shifted = ref
          .map((s) => s.map((p) => Offset(p.dx + 12.0, p.dy)).toList())
          .toList();
      final result = TracingEvaluator.evaluate(
        userStrokes: shifted,
        referenceStrokes: ref,
        canvasSize: const Size(300, 300),
        mode: DifficultyMode.paperExact,
      );
      expect(result.stars, 2);
      expect(result.avgDeviationPx, closeTo(12.0, 0.5));
    });

    test('large deviation (>20 px) still rewards 1 star for effort', () {
      final ref = ReferencePaths.forKey('line_standing');
      final far = ref
          .map((s) => s.map((p) => Offset(p.dx + 55.0, p.dy)).toList())
          .toList();
      final result = TracingEvaluator.evaluate(
        userStrokes: far,
        referenceStrokes: ref,
        canvasSize: const Size(300, 300),
        mode: DifficultyMode.paperExact,
      );
      expect(result.stars, 1);
      expect(result.avgDeviationPx, greaterThan(20.0));
    });

    test('adaptive mode scales gently across consecutive low stars', () {
      final ref = ReferencePaths.forKey('line_standing');
      final slightlyOff = ref
          .map((s) => s.map((p) => Offset(p.dx + 22.0, p.dy)).toList())
          .toList();
      final first = TracingEvaluator.evaluate(
        userStrokes: slightlyOff,
        referenceStrokes: ref,
        canvasSize: const Size(300, 300),
        mode: DifficultyMode.adaptive,
        consecutiveLowStars: 0,
      );
      final assisted = TracingEvaluator.evaluate(
        userStrokes: slightlyOff,
        referenceStrokes: ref,
        canvasSize: const Size(300, 300),
        mode: DifficultyMode.adaptive,
        consecutiveLowStars: 2,
      );
      expect(assisted.stars, greaterThanOrEqualTo(first.stars));
      expect(assisted.stars, 3);
    });

    test('every curriculum traceable item has a valid non-empty reference path',
        () {
      for (final item in CurriculumSeed.allTraceable()) {
        final paths = ReferencePaths.forKey(item.key);
        expect(paths, isNotEmpty, reason: 'Missing path for ${item.key}');
        expect(paths.first.length, greaterThanOrEqualTo(2),
            reason: 'Degenerate path for ${item.key}');
      }
    });

    test('reference templates are densely sampled for precise guidance', () {
      final standingLine = ReferencePaths.forKey('line_standing').single;
      expect(standingLine.length, greaterThan(30));
    });
  });
}
