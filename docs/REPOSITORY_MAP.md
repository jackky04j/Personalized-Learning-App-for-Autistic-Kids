# Repository Map

Use this guide to find the source for a feature, infrastructure concern, or project check. The app is organized around `core/`, `data/`, `domain/`, and `features/`; [ARCHITECTURE.md](ARCHITECTURE.md) explains the current boundaries and known coupling.

## Root files

| Path | Purpose |
| --- | --- |
| `README.md` | Project overview, screenshots, setup, product goals, and documentation links. |
| `requirements.txt` | Informational Flutter toolchain and command pointer; it is not a Python dependency list. |
| `pubspec.yaml` | Flutter/Dart SDK constraints and direct package dependencies. |
| `pubspec.lock` | Resolved Dart package versions for reproducible dependency installs. |
| `analysis_options.yaml` | Dart analyzer and lint configuration. |
| `.gitignore` | Excludes generated output and logs, local configuration, credentials, and signing files. |
| `.gitattributes` | Sets consistent text and line-ending behavior for Git. |
| `LICENSE` | Proprietary copyright and permitted-use terms. |
| `CHANGELOG.md` | Notable product and implementation changes. |
| `Run Pippo Learn.bat` | Optional Windows helper to build, install, and launch on one authorized Android device. |
| `firebase.json` | Firebase CLI paths for the included Firestore rules and indexes. |
| `firestore.rules` | Owner-scoped Firestore access rules; review before deployment. |
| `firestore.indexes.json` | Firestore composite index declarations. |
| `.github/workflows/flutter_ci.yml` | GitHub Actions workflow for analysis, tests, and Android release APK artifacts. |

## Flutter source: `lib/`

### App entry and shared infrastructure

| Path | Purpose |
| --- | --- |
| `lib/main.dart` | Initializes Flutter and `AppState`, then starts the app. |
| `lib/app.dart` | Configures themes, app lifecycle behavior, and named route generation. |
| `lib/core/config/app_metadata.dart` | Central app identity and metadata. |
| `lib/core/routing/app_routes.dart` | Named route constants used by the app. |
| `lib/core/theme/app_colors.dart` | Shared color palette and theme tokens. |
| `lib/core/theme/app_theme.dart` | Builds light/dark and high-contrast Material themes. |
| `lib/core/utils/date_utils_x.dart` | Date and streak-related helper functions. |
| `lib/core/utils/security_utils.dart` | Local password hashing and verification helpers. |
| `lib/core/utils/star_rating.dart` | Shared one-to-five-star rating scale, activity scoring, and mastery thresholds. |
| `lib/core/utils/validators.dart` | Shared input validation rules. |
| `lib/core/widgets/calm_card.dart` | Reusable calm-styled card widget. |
| `lib/core/widgets/lesson_vector_art.dart` | Vector-painted lesson shapes and related art. |
| `lib/core/widgets/parent_gate_dialog.dart` | Parent-gate interaction with multiplication products capped at 50. |
| `lib/core/widgets/pippo_mascot.dart` | Vector mascot widget and painter. |
| `lib/core/widgets/star_row.dart` | Accessible five-star rating presentation. |

### Data and persistence

| Path | Purpose |
| --- | --- |
| `lib/data/local/app_database.dart` | SQLite database setup, schema, and versioning. |
| `lib/data/local/local_auth_dao.dart` | Local account creation and authentication persistence. |
| `lib/data/local/local_learning_dao.dart` | Local profile, progress, attempt, schedule, and session persistence. |
| `lib/data/models/account_model.dart` | Account data model and user-role values. |
| `lib/data/models/child_profile.dart` | Child profile model. |
| `lib/data/models/learning_progress.dart` | Progress, stage completion, and learning-attempt models. |
| `lib/data/models/lesson_item.dart` | Lesson, poem, and color activity models. |
| `lib/data/models/schedule_and_badge.dart` | Schedule, daily-session, badge, and unlocked-badge models. |
| `lib/data/models/sensory_profile.dart` | Sensory preference and tracing difficulty model. |
| `lib/data/remote/firebase_sync_service.dart` | Optional Firebase Auth and Firestore integration. |
| `lib/data/repositories/app_state.dart` | Shared ChangeNotifier state and current coordinator for screens and data services. |
| `lib/data/seed/curriculum_seed.dart` | Built-in curriculum items, activities, poems, and badge definitions. |
| `lib/data/seed/reference_paths.dart` | Canonical tracing templates used by lessons and scoring. |

### Domain behavior

| Path | Purpose |
| --- | --- |
| `lib/domain/adaptive/adaptive_engine.dart` | Selects suggested learning tasks and adapts memory-game difficulty. |
| `lib/domain/audio/poem_line_matcher.dart` | Matches recognized speech against a poem line. |
| `lib/domain/audio/speech_recognition_service.dart` | Wraps the platform speech-recognition plugin. |
| `lib/domain/audio/tts_service.dart` | Wraps text-to-speech behavior and preferences. |
| `lib/domain/gamification/gamification_engine.dart` | Calculates streaks, milestone progress, and badges. |
| `lib/domain/tracing/tracing_evaluator.dart` | Normalizes strokes and calculates tracing scores. |

### Feature screens and widgets

| Path | Purpose |
| --- | --- |
| `lib/features/auth/login_screen.dart` | Sign-in and offline-demo entry screen; does not show copyright-holder names. |
| `lib/features/auth/signup_screen.dart` | Guardian account registration screen. |
| `lib/features/calm/calm_break_screen.dart` | Guided calm-break activity. |
| `lib/features/curriculum/module_list_screen.dart` | Curriculum item list for a selected module. |
| `lib/features/games/games_hub_screen.dart` | Color matching, memory matching, and word-association activities. |
| `lib/features/guardian/guardian_dashboard_screen.dart` | Parent-gated dashboard and guardian navigation. |
| `lib/features/guardian/widgets/guardian_analytics_tab.dart` | Guardian progress summaries and analytics cards. |
| `lib/features/guardian/widgets/guardian_settings_tab.dart` | Guardian profile and preference controls, profile age selection, and prominent log-out action. |
| `lib/features/guardian/widgets/module_progress_chart.dart` | Custom-painted module progress chart. |
| `lib/features/home/home_screen.dart` | Learner home, suggested task, streak summary, and module tiles. |
| `lib/features/learning/learning_stage_screen.dart` | Lesson shell and progression through learning stages. |
| `lib/features/learning/widgets/match_stage_view.dart` | Match-and-associate stage UI. |
| `lib/features/learning/widgets/recognize_stage_view.dart` | Recognition and audio-guidance stage UI. |
| `lib/features/learning/widgets/tracing_canvas.dart` | Interactive canvas for guided and freehand tracing. |
| `lib/features/onboarding/greeting_screen.dart` | Child profile introduction and setup flow with age selection starting at 5 years. |
| `lib/features/onboarding/sensory_setup_screen.dart` | Sensory, voice, and tracing preference setup. |
| `lib/features/poems/poems_list_screen.dart` | Poem list and paced poem-reading experience. |
| `lib/features/rewards/rewards_screen.dart` | Learner stars, streaks, and badge screen. |
| `lib/features/voice/voice_selection_screen.dart` | Voice selection and playback preview controls. |

## Tests: `test/`

| Path | Purpose |
| --- | --- |
| `test/adaptive_and_gamification_test.dart` | Tests adaptive task selection, streaks, badges, and password hashing. |
| `test/account_and_registration_test.dart` | Tests five-star display, parent-gate constraints and navigation, minimum age, attribution visibility, and log-out. |
| `test/poem_reader_test.dart` | Tests poem line recognition and progression behavior. |
| `test/theme_preference_test.dart` | Tests theme preference persistence and rendering behavior. |
| `test/tracing_canvas_test.dart` | Tests tracing-canvas interaction and repaint behavior. |
| `test/tracing_evaluator_test.dart` | Tests tracing normalization and scoring thresholds. |
| `test/star_persistence_test.dart` | Verifies five-star ratings survive SQLite and Firestore model mapping. |
| `test/widget_smoke_test.dart` | Smoke-tests app widgets and vector lesson art. |

## Android platform: `android/`

| Path | Purpose |
| --- | --- |
| `android/settings.gradle.kts` | Declares Android Gradle plugins and app modules. |
| `android/build.gradle.kts` | Shared Android Gradle build configuration. |
| `android/gradle.properties` | Android/Gradle build properties. |
| `android/gradle/wrapper/gradle-wrapper.properties` | Pins the Gradle wrapper distribution. |
| `android/gradle/wrapper/gradle-wrapper.jar` | Gradle wrapper bootstrap JAR. |
| `android/gradlew` / `android/gradlew.bat` | Unix and Windows Gradle wrapper launchers. |
| `android/app/build.gradle.kts` | App ID, SDK levels, Flutter integration, and signing configuration. |
| `android/app/src/main/AndroidManifest.xml` | Android app declaration and permissions. |
| `android/app/src/debug/AndroidManifest.xml` | Debug-only Android manifest additions. |
| `android/app/src/profile/AndroidManifest.xml` | Profile-build manifest additions. |
| `android/app/src/main/kotlin/com/vcet/pippo_learn/MainActivity.kt` | Native Android activity hosting Flutter. |
| `android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java` | Generated plugin registration bridge for Android. |
| `android/app/src/main/res/` | Android launch backgrounds, launcher icons, and styles. |
| `android/.gitignore` | Android-specific generated-file exclusions. |

## Documentation and screenshots: `docs/`

| Path | Purpose |
| --- | --- |
| `docs/PRODUCT_REQUIREMENTS.md` | Product Requirements Document (PRD): product problem, scope, requirements, and proposed validation measures. |
| `docs/USER_RESEARCH.md` | Public-source synthesis and a proposed ethical research plan; no participant findings are asserted. |
| `docs/ARCHITECTURE.md` | Current layer responsibilities, data flow, and future extension guidance. |
| `docs/ANDROID_RELEASE.md` | Android release build and signing instructions. |
| `docs/FIREBASE_SETUP.md` | Optional Firebase project setup and rules deployment. |
| `docs/images/login.png` | Emulator capture of the sign-in screen. |
| `docs/images/onboarding.png` | Emulator capture of the child-profile introduction. |
| `docs/images/sensory-setup.png` | Emulator capture of sensory preferences. |
| `docs/images/home.png` | Emulator capture of the learner home screen. |
| `docs/images/learning-stage.png` | Emulator capture of a staged tracing lesson. |

## Deliberately not included

The clean copy excludes Flutter/Gradle build output, local SDK paths, signing keys, Firebase service credentials, and the supplied academic presentation and reports. Local build products can be regenerated using the README setup commands.
