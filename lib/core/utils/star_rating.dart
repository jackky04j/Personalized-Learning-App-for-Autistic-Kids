// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

class StarRating {
  StarRating._();

  static const int maxStars = 5;
  static const int masteryThreshold = 4;
  static const int extraGuidanceThreshold = 3;

  static int forErrors(int errors) => (maxStars - errors).clamp(1, maxStars);

  static int forCorrectAnswers(int correctAnswers, int totalQuestions) {
    if (totalQuestions <= 0) return 1;
    return ((correctAnswers.clamp(0, totalQuestions) * maxStars) /
            totalQuestions)
        .round()
        .clamp(1, maxStars);
  }
}
