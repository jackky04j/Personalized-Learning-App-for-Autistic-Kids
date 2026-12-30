// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pippo_learn/core/theme/app_colors.dart';
import 'package:pippo_learn/core/widgets/calm_card.dart';
import 'package:pippo_learn/core/widgets/lesson_vector_art.dart';
import 'package:pippo_learn/core/widgets/pippo_mascot.dart';
import 'package:pippo_learn/core/widgets/star_row.dart';

void main() {
  testWidgets('StarRow renders filled and empty stars with semantics',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: StarRow(stars: 2))),
    );
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(3));
  });

  testWidgets('PippoMascot builds cleanly with reduced motion enabled',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home:
            Scaffold(body: PippoMascot(size: 100, happy: true, animate: false)),
      ),
    );
    expect(find.byType(PippoMascot), findsOneWidget);
  });

  testWidgets('CalmCard triggers tap callback', (WidgetTester tester) async {
    bool tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalmCard(
            onTap: () => tapped = true,
            child: const Text('Alphabets'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Alphabets'));
    expect(tapped, isTrue);
  });

  testWidgets('ShapeVectorIcon renders every shape and line without error',
      (WidgetTester tester) async {
    const ids = <String>[
      'circle',
      'square',
      'rectangle',
      'triangle',
      'diamond',
      'star',
      'standing',
      'sleeping',
      'slant_right',
      'slant_left',
      'wave',
      'zigzag',
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Wrap(
            children: ids
                .map(
                  (id) => ShapeVectorIcon(
                    shapeId: id,
                    color: AppColors.primary,
                    size: 32,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
    expect(find.byType(ShapeVectorIcon), findsNWidgets(ids.length));
  });
}
