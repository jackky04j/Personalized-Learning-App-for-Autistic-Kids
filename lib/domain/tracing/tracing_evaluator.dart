// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:math' as math;
import 'dart:ui';

import '../../data/models/sensory_profile.dart';
import '../../data/seed/reference_paths.dart';

/// Result returned by the coordinate-based tracing evaluation algorithm.
class TracingEvaluationResult {
  const TracingEvaluationResult({
    required this.stars,
    required this.avgDeviationPx,
    required this.coverageRatio,
    required this.feedbackTitle,
    required this.feedbackMessage,
    required this.accuracyPercent,
  });

  final int stars; // Always 1..5 for sincere attempts (effort rewarded!)
  final double avgDeviationPx; // Deviation in 300×300 reference coordinates
  final double coverageRatio; // Fraction of reference path covered (0..1)
  final String feedbackTitle;
  final String feedbackMessage;
  final int accuracyPercent; // 0..100 friendly display metric
}

/// Pure-Dart coordinate-based tracing evaluation engine implementing
/// Report Sections 3.3.2 & 3.4:
/// - Computes distance between drawn (X, Y) path and ideal template segments.
/// - Scales user coordinates into the canonical 300×300 space for resolution independence.
/// - Paper Exact scores 5★ at `<= 1 px`, 4★ at `<= 2 px`, and 3★ at `<= 4 px`.
/// - Attempts with deviation `<= 20 px` can earn 2★; other sincere attempts earn 1★.
/// - Closes the 4–10 px gap present in the printed report text continuously.
/// - Supports Adaptive / Easy modes to avoid frustrating neurodivergent learners.
class TracingEvaluator {
  TracingEvaluator._();

  static const double paperThreeStarMaxPx = 4.0;
  static const double paperTwoStarMaxPx = 20.0;

  static TracingEvaluationResult evaluate({
    required List<List<Offset>> userStrokes,
    required List<List<Offset>> referenceStrokes,
    required Size canvasSize,
    required DifficultyMode mode,
    int consecutiveLowStars = 0,
  }) {
    final safeW = canvasSize.width <= 0 ? 300.0 : canvasSize.width;
    final safeH = canvasSize.height <= 0 ? 300.0 : canvasSize.height;
    final scaleX = ReferencePaths.canvasSize / safeW;
    final scaleY = ReferencePaths.canvasSize / safeH;

    final scaledUserStrokes = userStrokes
        .where((s) => s.isNotEmpty)
        .map(
          (stroke) => stroke
              .map((p) => Offset(p.dx * scaleX, p.dy * scaleY))
              .toList(growable: false),
        )
        .toList(growable: false);

    double totalDrawnLength = 0.0;
    int rawPointCount = 0;
    for (final stroke in scaledUserStrokes) {
      rawPointCount += stroke.length;
      for (var i = 0; i < stroke.length - 1; i++) {
        totalDrawnLength += (stroke[i + 1] - stroke[i]).distance;
      }
    }

    if (rawPointCount < 2 ||
        totalDrawnLength < 12.0 ||
        referenceStrokes.isEmpty) {
      return const TracingEvaluationResult(
        stars: 1,
        avgDeviationPx: 99.0,
        coverageRatio: 0.0,
        feedbackTitle: 'Nice start!',
        feedbackMessage: 'Follow the dots slowly and trace a little more.',
        accuracyPercent: 10,
      );
    }

    // Resample drawn strokes densely so fast straight swipes are scored fairly.
    final userPoints =
        ReferencePaths.flattenDense(scaledUserStrokes, step: 3.0);

    // 1. Average distance from each user point to nearest reference segment.
    double totalDist = 0.0;
    for (final up in userPoints) {
      double best = double.infinity;
      for (final stroke in referenceStrokes) {
        if (stroke.length == 1) {
          best = math.min(best, (up - stroke.first).distance);
          continue;
        }
        for (var i = 0; i < stroke.length - 1; i++) {
          final d = _pointToSegmentDistance(up, stroke[i], stroke[i + 1]);
          if (d < best) best = d;
        }
      }
      totalDist += best;
    }
    final avgDeviation = totalDist / userPoints.length;

    // 2. Coverage: fraction of dense template samples within generous radius.
    final refSamples = ReferencePaths.flattenDense(referenceStrokes, step: 4.0);
    final coverageRadius = _coverageRadiusFor(mode, consecutiveLowStars);
    int covered = 0;
    for (final rp in refSamples) {
      bool hit = false;
      for (final up in userPoints) {
        if ((up - rp).distance <= coverageRadius) {
          hit = true;
          break;
        }
      }
      if (hit) covered++;
    }
    final coverage = refSamples.isEmpty ? 1.0 : covered / refSamples.length;

    // 3. Thresholds adjusted smoothly by selected difficulty mode.
    final (
      double threeMax,
      double twoMax,
      double minCovFor3,
      double minCovFor2
    ) = _thresholdsFor(mode, consecutiveLowStars);

    final stars = _starsFor(
      avgDeviation: avgDeviation,
      coverage: coverage,
      threeMax: threeMax,
      twoMax: twoMax,
      minCovFor3: minCovFor3,
      minCovFor2: minCovFor2,
    );

    // Friendly 0–100 percentage blending precision and completeness.
    final precisionScore =
        (1.0 - (avgDeviation / (twoMax * 2.2))).clamp(0.0, 1.0);
    final blended = (precisionScore * 0.55 + coverage * 0.45).clamp(0.05, 1.0);
    final pct = (blended * 100).round();

    final (String title, String message) = _feedbackFor(stars, coverage);

    return TracingEvaluationResult(
      stars: stars,
      avgDeviationPx: double.parse(avgDeviation.toStringAsFixed(1)),
      coverageRatio: double.parse(coverage.toStringAsFixed(2)),
      feedbackTitle: title,
      feedbackMessage: message,
      accuracyPercent: pct,
    );
  }

  static int _starsFor({
    required double avgDeviation,
    required double coverage,
    required double threeMax,
    required double twoMax,
    required double minCovFor3,
    required double minCovFor2,
  }) {
    if (avgDeviation <= threeMax * 0.25 && coverage >= 0.90) return 5;
    if (avgDeviation <= threeMax * 0.5 && coverage >= 0.82) return 4;
    if (avgDeviation <= threeMax && coverage >= minCovFor3) return 3;
    if (avgDeviation <= twoMax && coverage >= minCovFor2) return 2;
    return 1;
  }

  static (double, double, double, double) _thresholdsFor(
    DifficultyMode mode,
    int consecutiveLowStars,
  ) {
    switch (mode) {
      case DifficultyMode.paperExact:
        return (paperThreeStarMaxPx, paperTwoStarMaxPx, 0.72, 0.45);
      case DifficultyMode.standard:
        return (14.0, 28.0, 0.68, 0.40);
      case DifficultyMode.easy:
        return (24.0, 42.0, 0.55, 0.30);
      case DifficultyMode.adaptive:
        final assistBoost = (consecutiveLowStars.clamp(0, 3)) * 5.0;
        return (
          16.0 + assistBoost,
          32.0 + assistBoost,
          0.62 - assistBoost * 0.015,
          0.35
        );
    }
  }

  static double _coverageRadiusFor(
      DifficultyMode mode, int consecutiveLowStars) {
    switch (mode) {
      case DifficultyMode.paperExact:
        return 22.0;
      case DifficultyMode.standard:
        return 26.0;
      case DifficultyMode.easy:
        return 36.0;
      case DifficultyMode.adaptive:
        return 28.0 + (consecutiveLowStars.clamp(0, 3)) * 4.0;
    }
  }

  static (String, String) _feedbackFor(int stars, double coverage) {
    if (stars >= 4) {
      return ('Super Star!', 'Awesome tracing! Pippo is so proud of you!');
    }
    if (stars == 3) {
      return (
        'Great Job!',
        coverage < 0.65
            ? 'Try tracing the whole shape for an even better score.'
            : 'A lovely trace! Keep practicing to earn more stars.'
      );
    }
    if (stars == 2) {
      if (coverage < 0.65) {
        return ('Good Try!', 'Try tracing the whole shape for more stars.');
      }
      return (
        'Good Try!',
        'So close! One more calm try can earn even more stars.'
      );
    }
    return (
      'Good Effort!',
      'Every try helps you learn. Follow the guide dots slowly.'
    );
  }

  static double _pointToSegmentDistance(Offset p, Offset a, Offset b) {
    final dx = b.dx - a.dx;
    final dy = b.dy - a.dy;
    final lenSq = dx * dx + dy * dy;
    if (lenSq == 0.0) return (p - a).distance;
    final t =
        (((p.dx - a.dx) * dx + (p.dy - a.dy) * dy) / lenSq).clamp(0.0, 1.0);
    final proj = Offset(a.dx + t * dx, a.dy + t * dy);
    return (p - proj).distance;
  }
}
