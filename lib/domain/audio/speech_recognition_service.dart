// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as speech;

class SpeechRecognitionService {
  SpeechRecognitionService({speech.SpeechToText? recognizer})
      : _recognizer = recognizer ?? speech.SpeechToText();

  final speech.SpeechToText _recognizer;
  String? _localeId;

  bool get isListening => _recognizer.isListening;

  Future<bool> initialize({
    required ValueChanged<String> onStatus,
    required ValueChanged<String> onError,
  }) async {
    final available = await _recognizer.initialize(
      onStatus: onStatus,
      onError: (error) => onError(error.errorMsg),
    );
    if (!available) return false;

    final locales = await _recognizer.locales();
    String? findLocale(String languageTag) {
      for (final locale in locales) {
        if (locale.localeId.replaceAll('-', '_').toLowerCase() ==
            languageTag.toLowerCase()) {
          return locale.localeId;
        }
      }
      return null;
    }

    _localeId = findLocale('en_in') ??
        findLocale('en_us') ??
        (await _recognizer.systemLocale())?.localeId;
    return true;
  }

  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
  }) async {
    await _recognizer.listen(
      onResult: (result) =>
          onResult(result.recognizedWords, result.finalResult),
      listenOptions: speech.SpeechListenOptions(
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 4),
        localeId: _localeId,
        partialResults: false,
        cancelOnError: true,
      ),
    );
  }

  Future<void> stop() async {
    if (_recognizer.isListening) await _recognizer.stop();
  }

  void dispose() {
    if (_recognizer.isListening) {
      unawaited(_recognizer.cancel());
    }
  }
}
