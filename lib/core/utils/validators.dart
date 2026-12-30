// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

/// Simple, friendly input validators for auth and profile forms.
class Validators {
  Validators._();

  static final RegExp _emailRegex =
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Please enter your email';
    if (!_emailRegex.hasMatch(v)) return 'Please enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? displayName(String? value, {String field = 'name'}) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Please enter a $field';
    if (v.length > 60) return 'Keep it under 60 characters';
    return null;
  }
}
