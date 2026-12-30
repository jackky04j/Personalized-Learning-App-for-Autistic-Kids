// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pippo_learn/core/theme/app_theme.dart';
import 'package:pippo_learn/data/repositories/app_state.dart';

void main() {
  test('dark theme preference is persisted between app starts', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final state = AppState();
    addTearDown(state.dispose);

    await state.setDarkMode(true);

    final preferences = await SharedPreferences.getInstance();
    expect(state.isDarkMode, isTrue);
    expect(preferences.getBool('pippo_dark_mode'), isTrue);

    final restartedState = AppState();
    addTearDown(restartedState.dispose);
    await restartedState.initialize();
    expect(restartedState.isDarkMode, isTrue);
  });

  test('theme factory creates both light and dark themes', () {
    expect(
      AppTheme.build(highContrast: false, brightness: Brightness.light)
          .brightness,
      Brightness.light,
    );
    expect(
      AppTheme.build(highContrast: false, brightness: Brightness.dark)
          .brightness,
      Brightness.dark,
    );
  });
}
