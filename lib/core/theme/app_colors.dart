// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';

/// Calm, autism-friendly color tokens designed to minimize visual overload
/// while maintaining strong readability and gentle differentiation per module.
class AppColors {
  AppColors._();

  // Brand & Neutrals (Calming Soft Sky + Warm Cream)
  static const Color primary = Color(0xFF2B6CB0);
  static const Color primarySoft = Color(0xFFDBEAFE);
  static const Color secondary = Color(0xFF2C7A7B);
  static const Color secondarySoft = Color(0xFFD1FAF5);
  static const Color accent = Color(0xFFE07A5F);
  static const Color goldStar = Color(0xFFF6AD3C);
  static const Color emptyStar = Color(0xFFD6DCE5);

  // Soft Pastel Surfaces
  static const Color background = Color(0xFFF7F9FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEDF2F7);
  static const Color border = Color(0xFFE2E8F0);

  // High-Contrast Calm Mode Surfaces
  static const Color hcBackground = Color(0xFFFAFBFD);
  static const Color hcPrimary = Color(0xFF1A365D);
  static const Color hcBorder = Color(0xFF1A365D);

  // Text
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);

  // Module Pastel Cards (aligned with Report Fig 3.6 & Slide 7)
  static const Color moduleNumbers = Color(0xFFEDE4FA);
  static const Color moduleNumbersInk = Color(0xFF5B3A9E);
  static const Color moduleShapes = Color(0xFFDCF0FF);
  static const Color moduleShapesInk = Color(0xFF1E5D8C);
  static const Color moduleLines = Color(0xFFDCF5E7);
  static const Color moduleLinesInk = Color(0xFF226B49);
  static const Color moduleAlphabets = Color(0xFFFFE9D2);
  static const Color moduleAlphabetsInk = Color(0xFF9C4A1A);
  static const Color modulePoems = Color(0xFFFDE3EC);
  static const Color modulePoemsInk = Color(0xFF99305A);
  static const Color moduleVoices = Color(0xFFD7F2F0);
  static const Color moduleVoicesInk = Color(0xFF1B6863);
  static const Color moduleGames = Color(0xFFFFF4CC);
  static const Color moduleGamesInk = Color(0xFF8A6508);
  static const Color moduleCalm = Color(0xFFE3ECFF);
  static const Color moduleCalmInk = Color(0xFF2D4A8C);

  // Semantic feedback (never harsh neon red)
  static const Color success = Color(0xFF2F855A);
  static const Color successSoft = Color(0xFFE6F6EC);
  static const Color gentleWarning = Color(0xFFB7791F);
  static const Color gentleWarningSoft = Color(0xFFFEF6E4);
  static const Color gentleError = Color(0xFFC05656);
  static const Color gentleErrorSoft = Color(0xFFFDECEC);

  /// Rotating soft pastel palette for list tiles (Report Fig 3.7 & 3.8).
  static const List<Color> rowPastels = <Color>[
    Color(0xFFDCF0FF),
    Color(0xFFDCF5E7),
    Color(0xFFFFEED9),
    Color(0xFFFDE3EC),
    Color(0xFFEDE4FA),
    Color(0xFFD7F2F0),
    Color(0xFFFFF4CC),
    Color(0xFFFFE2E2),
  ];

  static const List<Color> avatarOptions = <Color>[
    Color(0xFF4A90D9),
    Color(0xFF3DA58A),
    Color(0xFFE07A5F),
    Color(0xFF8B6EC9),
    Color(0xFFD99B26),
    Color(0xFFD46A8E),
  ];

  static Color fromHex(String hex, {Color fallback = primary}) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    } else if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      if (value != null) return Color(value);
    }
    return fallback;
  }

  static String toHex(Color color) {
    final argb =
        color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
    return '#${argb.substring(2)}';
  }
}

extension PippoThemeColors on BuildContext {
  Color get appTextPrimary => Theme.of(this).colorScheme.onSurface;
  Color get appTextSecondary => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get appTextMuted =>
      Theme.of(this).colorScheme.onSurfaceVariant.withValues(alpha: 0.78);
  Color get appSurface => Theme.of(this).colorScheme.surface;
  Color get appSurfaceMuted =>
      Theme.of(this).colorScheme.surfaceContainerHighest;
  Color get appBorder => Theme.of(this).colorScheme.outlineVariant;
  Color get appPrimarySoft => Theme.of(this).colorScheme.primaryContainer;
  Color get appPrimaryInk => Theme.of(this).colorScheme.onPrimaryContainer;
}
