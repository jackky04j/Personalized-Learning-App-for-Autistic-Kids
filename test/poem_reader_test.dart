// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:pippo_learn/data/repositories/app_state.dart';
import 'package:pippo_learn/domain/audio/poem_line_matcher.dart';
import 'package:pippo_learn/domain/audio/speech_recognition_service.dart';
import 'package:pippo_learn/domain/audio/tts_service.dart';
import 'package:pippo_learn/features/poems/poems_list_screen.dart';

void main() {
  testWidgets('poem advances automatically when the spoken line matches',
      (WidgetTester tester) async {
    final recognizer = _FakeSpeechRecognitionService();
    final state = AppState(
      ttsService: _FakeTtsService(),
      speechRecognitionService: recognizer,
    );
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const MaterialApp(home: PoemsListScreen()),
      ),
    );

    await tester.tap(find.text('Johny Johny Yes Papa'));
    await tester.pumpAndSettle();
    expect(find.text('Johny, Johny,'), findsOneWidget);
    expect(find.text('Listening...'), findsOneWidget);
    expect(find.text('I said it · Next'), findsNothing);

    recognizer.recognize('wrong words');
    await tester.pumpAndSettle();
    expect(find.text('Johny, Johny,'), findsOneWidget);
    expect(find.text('I heard: wrong words'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    recognizer.recognize('Johny Johny');
    await tester.pumpAndSettle();
    expect(find.text('Yes, Papa?'), findsOneWidget);
    expect(find.text('Eating sugar?'), findsNothing);
  });

  test('line matcher accepts small recognition differences but rejects misses',
      () {
    expect(matchesPoemLine('Johny, Johny,', 'Johnny Johnny'), isTrue);
    expect(matchesPoemLine('star', 'stir'), isTrue);
    expect(
      matchesPoemLine('Twinkle, twinkle, little star', 'little star'),
      isFalse,
    );
    expect(matchesPoemLine('Yes, Papa?', ''), isFalse);
  });
}

class _FakeSpeechRecognitionService extends SpeechRecognitionService {
  ValueChanged<String>? _onStatus;
  void Function(String words, bool isFinal)? _onResult;
  bool _isListening = false;

  @override
  bool get isListening => _isListening;

  @override
  Future<bool> initialize({
    required ValueChanged<String> onStatus,
    required ValueChanged<String> onError,
  }) async {
    _onStatus = onStatus;
    return true;
  }

  @override
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
  }) async {
    _onResult = onResult;
    _isListening = true;
    _onStatus?.call('listening');
  }

  void recognize(String words) {
    _isListening = false;
    _onResult?.call(words, true);
    _onStatus?.call('notListening');
  }

  @override
  Future<void> stop() async {
    _isListening = false;
  }

  @override
  void dispose() {}
}

class _FakeTtsService extends TtsService {
  @override
  Future<void> speakInIndianEnglishAndWait(String text) async {}

  @override
  Future<void> stop() async {}

  @override
  void dispose() {}
}
