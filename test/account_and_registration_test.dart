import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pippo_learn/core/utils/star_rating.dart';
import 'package:pippo_learn/core/widgets/parent_gate_dialog.dart';
import 'package:pippo_learn/core/widgets/star_row.dart';
import 'package:pippo_learn/data/models/child_profile.dart';
import 'package:pippo_learn/data/models/sensory_profile.dart';
import 'package:pippo_learn/data/repositories/app_state.dart';
import 'package:pippo_learn/domain/audio/tts_service.dart';
import 'package:pippo_learn/features/auth/login_screen.dart';
import 'package:pippo_learn/features/guardian/guardian_dashboard_screen.dart';
import 'package:pippo_learn/features/guardian/widgets/guardian_settings_tab.dart';
import 'package:pippo_learn/features/onboarding/greeting_screen.dart';
import 'package:provider/provider.dart';

void main() {
  test('parent-gate questions only use valid products up to 50', () {
    expect(ParentGateQuestion.isValidFactorPair(10, 5), isTrue);
    expect(ParentGateQuestion.isValidFactorPair(8, 6), isTrue);
    expect(ParentGateQuestion.isValidFactorPair(7, 7), isTrue);
    expect(ParentGateQuestion.isValidFactorPair(7, 8), isFalse);
    for (var seed = 0; seed < 100; seed++) {
      final question = ParentGateQuestion.random(random: Random(seed));
      expect(question.answer, lessThanOrEqualTo(50));
      expect(
        ParentGateQuestion.isValidFactorPair(question.left, question.right),
        isTrue,
      );
    }
  });

  testWidgets('star row displays five stars and announces its rating',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: StarRow(stars: 5)),
      ),
    );

    expect(StarRating.maxStars, 5);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == '5 out of 5 stars',
      ),
      findsOneWidget,
    );
  });

  testWidgets('registration age slider starts at five years',
      (WidgetTester tester) async {
    final state = AppState(ttsService: _SilentTtsService());
    addTearDown(state.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const MaterialApp(home: GreetingScreen()),
      ),
    );
    await tester.pump();

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, 5);
    expect(slider.value, 5);
    expect(slider.max, 12);
  });

  testWidgets('login screen does not display copyright holder names',
      (WidgetTester tester) async {
    final state = AppState();
    addTearDown(state.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    expect(find.textContaining('Dhruv Kajare'), findsNothing);
    expect(find.textContaining('Jainam Jain'), findsNothing);
  });

  testWidgets('additional child age slider cannot go below five',
      (WidgetTester tester) async {
    final profile = ChildProfile(
      id: 'child-1',
      ownerUid: 'guardian-1',
      name: 'Learner',
      ageYears: 5,
      avatarColorHex: '#4A90D9',
      sensoryProfile: const SensoryProfile(),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    final state = _ProfileSettingsTestAppState(profile);
    addTearDown(state.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const MaterialApp(
          home: Scaffold(body: GuardianSettingsTab()),
        ),
      ),
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    final slider = tester.widget<Slider>(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Slider),
      ),
    );
    expect(slider.min, 5);
    expect(slider.value, 5);
    expect(slider.max, 12);
  });

  testWidgets('settings log out action signs out and returns to login',
      (WidgetTester tester) async {
    final state = _SignOutTestAppState();
    addTearDown(state.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          home: const Scaffold(body: GuardianSettingsTab()),
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const Scaffold(body: Text('Login screen')),
          ),
        ),
      ),
    );

    expect(find.text('Log Out'), findsOneWidget);
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();

    expect(state.didSignOut, isTrue);
    expect(find.text('Login screen'), findsOneWidget);
  });

  testWidgets('guardian settings remains stable after passing parent gate',
      (WidgetTester tester) async {
    final profile = ChildProfile(
      id: 'child-1',
      ownerUid: 'guardian-1',
      name: 'Learner',
      ageYears: 5,
      avatarColorHex: '#4A90D9',
      sensoryProfile: const SensoryProfile(),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    final state = _ProfileSettingsTestAppState(profile);
    addTearDown(state.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const _ParentGateNavigationTestApp(),
      ),
    );
    await tester.tap(find.text('Open guardian dashboard'));
    await tester.pumpAndSettle();

    final question = tester.widget<Text>(find.textContaining('×')).data!;
    final factors = RegExp(r'(\d+)\s*×\s*(\d+)').firstMatch(question)!;
    final answer = int.parse(factors.group(1)!) * int.parse(factors.group(2)!);
    await tester.enterText(find.byType(TextField), '$answer');
    await tester.tap(find.text('Enter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings & Routine'));
    await tester.pumpAndSettle();

    expect(find.byType(Slider), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byType(Slider).first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider).first, const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

class _SilentTtsService extends TtsService {
  @override
  Future<void> speak(String text, {bool force = false}) async {}
}

class _SignOutTestAppState extends AppState {
  bool didSignOut = false;

  @override
  Future<void> signOut() async {
    didSignOut = true;
  }
}

class _ProfileSettingsTestAppState extends AppState {
  _ProfileSettingsTestAppState(this._profile);

  ChildProfile _profile;

  @override
  ChildProfile get activeChild => _profile;

  @override
  List<ChildProfile> get children => <ChildProfile>[_profile];

  @override
  Future<void> updateSensoryProfile(SensoryProfile sensoryProfile) async {
    _profile = _profile.copyWith(sensoryProfile: sensoryProfile);
    notifyListeners();
  }
}

class _ParentGateNavigationTestApp extends StatelessWidget {
  const _ParentGateNavigationTestApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                if (await showParentGateDialog(context) && context.mounted) {
                  await Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const GuardianDashboardScreen(),
                    ),
                  );
                }
              },
              child: const Text('Open guardian dashboard'),
            ),
          ),
        ),
      ),
    );
  }
}
