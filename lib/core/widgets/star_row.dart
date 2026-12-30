// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/star_rating.dart';

/// Displays 0–5 earned stars for any lesson or attempt.
class StarRow extends StatelessWidget {
  const StarRow({
    super.key,
    required this.stars,
    this.maxStars = StarRating.maxStars,
    this.size = 20,
    this.alignment = MainAxisAlignment.center,
  });

  final int stars;
  final int maxStars;
  final double size;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final clamped = stars.clamp(0, maxStars);
    return Semantics(
      label: '$clamped out of $maxStars stars',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: alignment,
        children: List<Widget>.generate(maxStars, (index) {
          final filled = index < clamped;
          return Icon(
            filled ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: filled ? AppColors.goldStar : AppColors.emptyStar,
          );
        }),
      ),
    );
  }
}
