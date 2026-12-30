import 'package:flutter_test/flutter_test.dart';
import 'package:pippo_learn/data/models/learning_progress.dart';

void main() {
  test('learning progress preserves ratings through five stars', () {
    final progress = LearningProgress.fromSqlMap(<String, Object?>{
      'child_id': 'child-1',
      'item_key': 'line_standing',
      'module': 'lines',
      'best_stars': 5,
      'attempts_count': 1,
      'best_accuracy_px': 0.0,
      'last_accuracy_px': 0.0,
      'completed_stages': 0,
      'needs_support': 0,
      'updated_at': '2026-01-01T00:00:00.000',
    });

    expect(progress.bestStars, 5);
    expect(progress.toFirestoreMap()['bestStars'], 5);
    expect(
      LearningProgress.fromSqlMap(<String, Object?>{
        'child_id': 'child-1',
        'item_key': 'line_standing',
        'module': 'lines',
        'best_stars': 3,
        'updated_at': '2026-01-01T00:00:00.000',
      }).bestStars,
      3,
    );
  });

  test('attempt records preserve five-star ratings in SQLite and Firestore',
      () {
    final attempt = LearningAttempt.fromSqlMap(<String, Object?>{
      'id': 'attempt-1',
      'child_id': 'child-1',
      'item_key': 'line_standing',
      'module': 'lines',
      'stage': 'guidedTrace',
      'stars': 5,
      'avg_deviation_px': 0.0,
      'coverage_ratio': 1.0,
      'duration_ms': 1000,
      'timestamp': '2026-01-01T00:00:00.000',
    });

    expect(attempt.stars, 5);
    expect(attempt.toFirestoreMap()['stars'], 5);
  });
}
