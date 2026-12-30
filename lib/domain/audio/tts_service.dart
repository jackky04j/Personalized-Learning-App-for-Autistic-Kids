// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../data/models/sensory_profile.dart';

/// Isolated, low-overhead wrapper around `flutter_tts` providing calming,
/// customizable voice output honoring guardian sensory preferences (Report Fig 3.10).
class TtsService {
  TtsService();

  FlutterTts? _tts;
  bool _initialized = false;
  SensoryProfile _profile = const SensoryProfile();

  SensoryProfile get currentProfile => _profile;

  Future<void> _ensureInit() async {
    if (_initialized || kIsWeb) return;
    try {
      _tts = FlutterTts();
      await _tts!.setLanguage('en-US');
      await _tts!.awaitSpeakCompletion(false);
      await applyProfile(_profile);
      _initialized = true;
    } catch (_) {
      // Gracefully no-op on test runners or devices without TTS engine.
      _initialized = false;
    }
  }

  Future<void> applyProfile(
    SensoryProfile profile, {
    String? preferredLocale,
  }) async {
    _profile = profile;
    if (_tts == null) return;
    try {
      await _tts!.setSpeechRate(profile.speechRate);
      await _tts!.setVolume(profile.volume);
      // Slight pitch modulation distinguishes male/female voices reliably
      // across Android TTS engines even when specific voice packs aren't installed.
      final adjustedPitch = profile.voiceGender == 'male'
          ? (profile.speechPitch * 0.82).clamp(0.55, 1.8)
          : (profile.speechPitch * 1.08).clamp(0.65, 2.0);
      await _tts!.setPitch(adjustedPitch);

      final dynamic rawVoices = await _tts!.getVoices;
      if (rawVoices is List) {
        final target = profile.voiceGender.toLowerCase();
        for (final v in rawVoices) {
          if (v is Map) {
            final name = (v['name'] ?? '').toString().toLowerCase();
            final locale = (v['locale'] ?? '')
                .toString()
                .toLowerCase()
                .replaceAll('_', '-');
            if (!locale.startsWith('en')) continue;
            if (preferredLocale != null &&
                !locale.startsWith(
                  preferredLocale.toLowerCase().replaceAll('_', '-'),
                )) {
              continue;
            }
            final matchesFemale = target == 'female' &&
                (name.contains('female') ||
                    name.contains('samantha') ||
                    name.contains('tpd') ||
                    name.contains('sfg'));
            final matchesMale = target == 'male' &&
                (name.contains('male') ||
                    name.contains('iol') ||
                    name.contains('iom') ||
                    name.contains('david'));
            if (matchesFemale || matchesMale) {
              await _tts!.setVoice(<String, String>{
                'name': v['name'].toString(),
                'locale': v['locale'].toString(),
              });
              break;
            }
          }
        }
      }
    } catch (_) {
      // Ignore engine-specific errors gracefully.
    }
  }

  Future<void> speak(String text, {bool force = false}) async {
    if ((!_profile.audioEnabled && !force) || text.trim().isEmpty) return;
    await _ensureInit();
    try {
      await _tts?.stop();
      await _tts?.speak(text);
    } catch (_) {
      // Silent fallback if TTS is unavailable.
    }
  }

  Future<void> speakInIndianEnglishAndWait(String text) async {
    if (!_profile.audioEnabled || text.trim().isEmpty) return;
    await _ensureInit();
    final tts = _tts;
    if (tts == null) return;

    var preferredLocale = 'en-IN';
    try {
      await tts.stop();
      final languageAvailable = await tts.setLanguage(preferredLocale);
      if (languageAvailable == 0) {
        preferredLocale = 'en-US';
        await tts.setLanguage(preferredLocale);
      }
      await applyProfile(_profile, preferredLocale: preferredLocale);
      await tts.awaitSpeakCompletion(true);
      await tts.speak(text);
    } catch (_) {
      // Keep poem practice available if the device TTS engine is unavailable.
    } finally {
      try {
        await tts.awaitSpeakCompletion(false);
      } catch (_) {
        // Ignore engine-specific completion errors.
      }
    }
  }

  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {
      // Ignore.
    }
  }

  void dispose() {
    stop();
  }
}
