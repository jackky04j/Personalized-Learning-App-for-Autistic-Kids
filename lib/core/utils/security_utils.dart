// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Security utilities for local offline account authentication.
/// Uses per-user random salt + iterated SHA-256 stretching (never plaintext).
class SecurityUtils {
  SecurityUtils._();

  static final Random _secureRandom = Random.secure();

  static String generateSalt({int length = 16}) {
    final bytes = List<int>.generate(length, (_) => _secureRandom.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPassword(String password, String salt) {
    List<int> digest = utf8.encode('$salt::$password::pippo_learn_v1');
    for (var i = 0; i < 1200; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64UrlEncode(digest);
  }

  static bool verifyPassword(String password, String salt, String expectedHash) {
    final candidate = hashPassword(password, salt);
    if (candidate.length != expectedHash.length) return false;
    var diff = 0;
    for (var i = 0; i < candidate.length; i++) {
      diff |= candidate.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }

  static String generateId([String prefix = 'id']) {
    final ts = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final rand = _secureRandom.nextInt(1 << 24).toRadixString(36);
    return '${prefix}_${ts}_$rand';
  }
}
