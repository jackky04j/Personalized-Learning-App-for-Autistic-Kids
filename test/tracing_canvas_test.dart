// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pippo_learn/data/seed/reference_paths.dart';
import 'package:pippo_learn/features/learning/widgets/tracing_canvas.dart';

void main() {
  testWidgets('repaints when in-progress stroke points change',
      (WidgetTester tester) async {
    final userStrokes = <List<Offset>>[];
    final referenceStrokes = ReferencePaths.forKey('line_standing');

    Widget buildCanvas() => MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                height: 300,
                child: TracingCanvas(
                  referenceStrokes: referenceStrokes,
                  userStrokes: userStrokes,
                  showGuide: false,
                  onStrokeStart: (_) {},
                  onStrokeUpdate: (_) {},
                  onStrokeEnd: () {},
                  onSizeKnown: (_) {},
                ),
              ),
            ),
          ),
        );

    await tester.pumpWidget(buildCanvas());
    final canvasFinder = find.descendant(
      of: find.byType(TracingCanvas),
      matching: find.byType(CustomPaint),
    );
    final oldPainter = tester.widget<CustomPaint>(canvasFinder).painter!;

    userStrokes.add(<Offset>[const Offset(40, 40)]);
    userStrokes.single.add(const Offset(90, 90));
    await tester.pumpWidget(buildCanvas());

    final newPainter = tester.widget<CustomPaint>(canvasFinder).painter!;
    expect(newPainter.shouldRepaint(oldPainter), isTrue);
  });

  testWidgets('touching the tracing canvas immediately stops the demo',
      (WidgetTester tester) async {
    var guideInteractionStarted = false;
    final referenceStrokes = ReferencePaths.forKey('line_standing');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              height: 300,
              child: TracingCanvas(
                referenceStrokes: referenceStrokes,
                userStrokes: const <List<Offset>>[],
                showGuide: true,
                animateGuide: true,
                onGuideInteractionStart: () => guideInteractionStarted = true,
                onStrokeStart: (_) {},
                onStrokeUpdate: (_) {},
                onStrokeEnd: () {},
                onSizeKnown: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    final gesture =
        await tester.startGesture(tester.getCenter(find.byType(TracingCanvas)));
    expect(guideInteractionStarted, isTrue);
    await gesture.up();
  });
}
