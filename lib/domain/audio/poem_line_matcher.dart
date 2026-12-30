// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

const double poemLineSimilarityThreshold = 0.75;

bool matchesPoemLine(String expected, String spoken) {
  final expectedText = _normalize(expected);
  final spokenText = _normalize(spoken);
  if (expectedText.isEmpty || spokenText.isEmpty) return false;
  if (expectedText == spokenText) return true;

  final distance = _levenshteinDistance(expectedText, spokenText);
  final longestLength = expectedText.length > spokenText.length
      ? expectedText.length
      : spokenText.length;
  return 1 - distance / longestLength >= poemLineSimilarityThreshold;
}

String _normalize(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

int _levenshteinDistance(String first, String second) {
  var previous = List<int>.generate(second.length + 1, (index) => index);
  for (var row = 1; row <= first.length; row++) {
    final current = <int>[row];
    for (var column = 1; column <= second.length; column++) {
      final substitutionCost =
          first.codeUnitAt(row - 1) == second.codeUnitAt(column - 1) ? 0 : 1;
      current.add(<int>[
        current[column - 1] + 1,
        previous[column] + 1,
        previous[column - 1] + substitutionCost,
      ].reduce((a, b) => a < b ? a : b));
    }
    previous = current;
  }
  return previous.last;
}
