# Pippo Learn

**Calm, personalized, offline-first learning practice for young autistic learners.**

Pippo Learn is an Android-first Flutter application for early learning practice. It combines short, structured activities with sensory preferences and a guardian view of progress. The current build includes an offline demo, SQLite persistence, optional Firebase integration, and a staged tracing experience.

> Pippo Learn is an educational prototype, not a diagnostic, clinical, or therapeutic product. Its impact has not yet been evaluated in a formal user study.

## See the app

These screens were captured from the app running in an Android emulator. The onboarding profile is demo data.

| Offline-first sign-in | Learner home | Four-stage learning |
| --- | --- | --- |
| ![Pippo Learn sign-in screen](docs/images/login.png) | ![Pippo Learn learner home screen](docs/images/home.png) | ![Standing Line learning screen with Listen, Trace, Write, and Match stages](docs/images/learning-stage.png) |

| Child onboarding | Sensory preferences |
| --- | --- |
| ![Child profile onboarding](docs/images/onboarding.png) | ![Sensory comfort preferences](docs/images/sensory-setup.png) |

## Problem and approach

Learning activities do not work the same way for every child. A fixed pace, noisy interface, or single interaction style can make practice less comfortable or accessible. Pippo Learn explores a calmer alternative: let a guardian set preferences, offer predictable activities, and make local practice available without requiring an account or network connection.

The app's learning loop is:

1. **Recognize** a letter, number, shape, or pre-writing line with visual and optional audio guidance.
2. **Trace** a guided path, then try freehand writing.
3. **Match** the item with a related word, picture, or concept.
4. **Review** one-to-five-star ratings, streaks, and practice summaries from the learner or guardian screens.

Audio, reduced motion, contrast, voice, and tracing difficulty can be adjusted. The app is offline-first; Firebase sign-in and Firestore synchronization are optional and require a project-specific configuration.

## What is included

- Alphabet, number, shape, line, poem, and matching activities.
- A four-stage learning flow and coordinate-based tracing evaluation.
- Child age selection ranges from 5–12 years; guardians can log out from the top of the Settings & Routine page.
- Optional text-to-speech and speech recognition for poem practice.
- Local SQLite accounts, child profiles, and learning progress.
- Guardian settings and progress screens, including a five-star activity rating system.
- Optional Firebase Auth and Firestore integration with owner-scoped rules.
- Unit and widget tests, static analysis, and a GitHub Actions workflow.

## Architecture at a glance

The project uses a **layered, Clean Architecture-inspired structure**. The layers make responsibilities easier to find, but the implementation is not a strict Clean Architecture template: `AppState` currently coordinates much of the application state and feature screens use it directly.

```text
lib/
├── core/       # Shared theme, routing, utilities, and UI building blocks
├── domain/     # Tracing, adaptive learning, audio, and gamification logic
├── data/       # Models, SQLite DAOs, Firebase adapter, state coordinator, seed data
└── features/   # Screens and feature-specific widgets
```

For the layer responsibilities and current boundaries, see [Architecture](docs/ARCHITECTURE.md). For a file-by-file guide, see the [Repository Map](docs/REPOSITORY_MAP.md).

## Try it locally

### Prerequisites

- Flutter stable SDK compatible with the Dart constraint in `pubspec.yaml` (`>=3.4.0 <4.0.0`).
- Android Studio / Android SDK and JDK 17 for Android builds.
- An Android emulator or connected Android device to run the app.

The repository was verified locally with Flutter 3.50.4 and Dart 3.14.4.

### Setup and checks

From the repository root:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

On the sign-in screen, select **Try Demo Offline** to explore without configuring an account or Firebase. The demo creates local sample profile data on the device.

`pubspec.yaml` and `pubspec.lock` are the authoritative Flutter dependency manifests. The requested root `requirements.txt` is a short toolchain/setup pointer for this Dart project; it does not define Python packages and should not be installed with `pip`.

### Optional Firebase setup

The app can run locally without Firebase. To enable cloud features:

1. Create a Firebase project and enable Email/Password Authentication and Cloud Firestore.
2. Add your own `android/app/google-services.json`. Do not commit this file.
3. Follow [Firebase Setup](docs/FIREBASE_SETUP.md) and deploy the included Firestore rules and indexes.

The rules in this repository should be reviewed against the Firebase project and data model before accepting real child data. Redeploy the Firestore rules after updates so five-star ratings are accepted.

## Product and research documents

- [Product Requirements Document (PRD)](docs/PRODUCT_REQUIREMENTS.md) - goals, scope, user needs, requirements, and proposed success measures. This is a product specification, not a pre-device audit.
- [User Research](docs/USER_RESEARCH.md) - sourced desk research, assumptions to validate, and a responsible primary-research plan. No participant interviews are claimed.
- [Architecture](docs/ARCHITECTURE.md) - module boundaries and data flow.
- [Repository Map](docs/REPOSITORY_MAP.md) - what each source file and important project path contains.
- [Android Release Guide](docs/ANDROID_RELEASE.md) - local Android packaging and release signing.
- [Firebase Setup](docs/FIREBASE_SETUP.md) - optional cloud configuration.
- [Changelog](CHANGELOG.md) - notable implementation history.

## Impact and limitations

The intended impact is to make short learning activities easier to personalize and to give guardians a clearer view of practice. These are product goals, not established outcomes. Before making claims about learning gains, accessibility, or therapeutic benefit, the project needs usability testing with autistic learners and caregivers, appropriate consent and assent, and a carefully designed evaluation.

Known boundaries include:

- Android is the current supported platform; other platforms have not been validated.
- Firebase is optional and requires maintainers to configure their own project.
- Speech recognition behavior depends on device services and may involve network processing.
- Schedules and reminders should be checked on target devices before being relied on.
- This repository contains no raw interview data or clinical evaluation.

## Repository and publication notes

Build output, local SDK configuration, signing material, Firebase service credentials, generated logs, and the supplied academic presentation and reports are not part of this clean copy. Generated log files and directories are ignored; the curated [Changelog](CHANGELOG.md) remains tracked.

The included [LICENSE](LICENSE) is proprietary and all-rights-reserved. Public visibility on GitHub does not grant permission to reuse or redistribute the software. Confirm all listed rights holders' authorization before publishing this repository publicly.

## Credits

Developed by the project authors listed in [LICENSE](LICENSE). Pippo Learn's content and implementation are its own.
