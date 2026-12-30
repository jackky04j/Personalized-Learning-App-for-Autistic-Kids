// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

/// Unified immutable representation of any traceable / learnable curriculum item
/// across Alphabets, Numbers, Shapes, and Lines.
class LessonItem {
  const LessonItem({
    required this.key,
    required this.module,
    required this.symbol,
    required this.title,
    required this.speakText,
    required this.hint,
    this.wordPrimary = '',
    this.wordSecondary = '',
    this.countValue,
    this.shapeId,
    this.isTraceable = true,
  });

  final String key;
  final String module; // 'alphabets' | 'numbers' | 'shapes' | 'lines'
  final String symbol; // e.g., 'A', '3', '○', '|'
  final String title; // e.g., 'A', '3', 'Circle', 'Standing Line'
  final String speakText;
  final String hint;
  final String wordPrimary; // e.g., 'Apple'
  final String wordSecondary; // e.g., 'Airplane'
  final int? countValue; // for Numbers dot counting
  final String? shapeId; // for Shapes & Lines vector painter
  final bool isTraceable;
}

class PoemItem {
  const PoemItem({
    required this.key,
    required this.title,
    required this.summary,
    required this.lines,
    required this.iconName,
  });

  final String key;
  final String title;
  final String summary;
  final List<String> lines;
  final String iconName;
}

class ColorLessonItem {
  const ColorLessonItem({
    required this.key,
    required this.name,
    required this.colorHex,
    required this.example,
  });

  final String key;
  final String name;
  final String colorHex;
  final String example;
}
