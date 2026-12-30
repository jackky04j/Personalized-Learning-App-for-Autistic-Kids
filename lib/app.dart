// Copyright (c) 2025-2026 Dhruv Kajare, Juhi Nale, Naina Kothari, Jainam Jain.
// All Rights Reserved. Proprietary educational software (VCET, University of Mumbai).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/config/app_metadata.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'data/models/lesson_item.dart';
import 'data/repositories/app_state.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/signup_screen.dart';
import 'features/calm/calm_break_screen.dart';
import 'features/curriculum/module_list_screen.dart';
import 'features/games/games_hub_screen.dart';
import 'features/guardian/guardian_dashboard_screen.dart';
import 'features/home/home_screen.dart';
import 'features/learning/learning_stage_screen.dart';
import 'features/onboarding/greeting_screen.dart';
import 'features/onboarding/sensory_setup_screen.dart';
import 'features/poems/poems_list_screen.dart';
import 'features/rewards/rewards_screen.dart';
import 'features/voice/voice_selection_screen.dart';

/// Root MaterialApp configured dynamically from the active child's sensory
/// profile (high-contrast mode, calm theme, predictable named routing).
class PippoLearnApp extends StatefulWidget {
  const PippoLearnApp({super.key});

  @override
  State<PippoLearnApp> createState() => _PippoLearnAppState();
}

class _PippoLearnAppState extends State<PippoLearnApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      context.read<AppState>().flushSessionTime();
    }
  }

  @override
  Widget build(BuildContext context) {
    final highContrast =
        context.select<AppState, bool>((s) => s.sensory.highContrast);
    final reducedMotion =
        context.select<AppState, bool>((s) => s.sensory.reducedMotion);
    final isDarkMode = context.select<AppState, bool>((s) => s.isDarkMode);

    return MaterialApp(
      title: AppMetadata.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(
        highContrast: highContrast,
        brightness: Brightness.light,
      ),
      darkTheme: AppTheme.build(
        highContrast: highContrast,
        brightness: Brightness.dark,
      ),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: const Duration(milliseconds: 240),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            disableAnimations: media.disableAnimations || reducedMotion,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      initialRoute: AppRoutes.splash,
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    Widget page;
    switch (settings.name) {
      case AppRoutes.splash:
        page = const _StartupRouter();
      case AppRoutes.login:
        page = const LoginScreen();
      case AppRoutes.signUp:
        page = const SignUpScreen();
      case AppRoutes.greeting:
        page = const GreetingScreen();
      case AppRoutes.sensorySetup:
        final args = settings.arguments as Map<String, dynamic>?;
        page = SensorySetupScreen(
          childName: args?['name'] as String? ?? 'Buddy',
          ageYears: args?['age'] as int? ?? 5,
          avatarColorHex: args?['color'] as String? ?? '#4A90D9',
        );
      case AppRoutes.home:
        page = const HomeScreen();
      case AppRoutes.alphabets:
        page = const ModuleListScreen(module: 'alphabets');
      case AppRoutes.numbers:
        page = const ModuleListScreen(module: 'numbers');
      case AppRoutes.shapes:
        page = const ModuleListScreen(module: 'shapes');
      case AppRoutes.lines:
        page = const ModuleListScreen(module: 'lines');
      case AppRoutes.poems:
        page = const PoemsListScreen();
      case AppRoutes.voices:
        page = const VoiceSelectionScreen();
      case AppRoutes.games:
        page = const GamesHubScreen();
      case AppRoutes.rewards:
        page = const RewardsScreen();
      case AppRoutes.calm:
        page = const CalmBreakScreen();
      case AppRoutes.guardian:
        page = const GuardianDashboardScreen();
      case AppRoutes.learning:
        final item = settings.arguments as LessonItem;
        page = LearningStageScreen(item: item);
      default:
        page = const _StartupRouter();
    }

    final reducedMotion = context.read<AppState>().sensory.reducedMotion;
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: Duration(milliseconds: reducedMotion ? 0 : 240),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (routeContext, animation, __, child) {
        if (reducedMotion || MediaQuery.disableAnimationsOf(routeContext)) {
          return child;
        }
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.025, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _StartupRouter extends StatelessWidget {
  const _StartupRouter();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (!state.isSignedIn) {
      return const LoginScreen();
    }
    if (state.activeChild == null) {
      return const GreetingScreen();
    }
    return const HomeScreen();
  }
}
