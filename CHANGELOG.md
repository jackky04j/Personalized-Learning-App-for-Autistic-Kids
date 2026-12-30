# Changelog

All notable changes to **Pippo Learn** are documented here.

## [Unreleased]
### Improved
- Set the minimum selectable age to 5 years in child profile setup and add-profile settings.
- Moved the guardian log-out action to the top of Settings & Routine and made it available without an active child profile.
- Removed copyright-holder names from app UI attribution footers.
- Added widget tests for both age sliders, login attribution, and settings log-out navigation.
- Densified trace templates and scoring resampling for more useful drawing guidance and accuracy measurement.
- Added a directional tracing demonstration with numbered stroke starts, guide dots, replay, and immediate stop on canvas touch; reduced-motion mode keeps the static guide.
- Reworked poem practice to show one lyric at a time, read audio only when requested, and advance only when the learner chooses.
- Added a persisted light/dark theme preference in Guardian settings and theme-aware app surfaces.
- Added restrained route and card feedback animations that respect reduced-motion settings.
- Added a Windows one-click Android launcher using ADB non-streaming installation to work around streamed-install failures.
- Fixed trace strokes not repainting during drawing by snapshotting mutable input strokes before painting.
- Added one-to-five-star ratings across tracing and completed activities, updated progress persistence and Firestore validation, and set four stars as the mastery threshold.
- Fixed the parent-gate dialog disposing its answer controller before the closing transition finished; added a regression test for entering Guardian Settings.
- Limited parent-gate multiplication questions to products of 50 or less.
- Replaced the Firebase setup hint in offline status with neutral offline wording.
- Refreshed the README sign-in screenshot to match the current offline status text.

### Verification
- `flutter analyze`: no issues after the latest changes.
- `flutter test`: all 32 tests passed after the latest changes.
- `flutter build apk --debug`: succeeded after the latest changes.
- `flutter build apk --release --split-per-abi`: succeeded for ARMv7, ARM64, and x86_64.
- Previous build installed and launched on Motorola edge 70 pro (Android 17/API 37). The latest repaint-fix APK built, but its deployment attempt was interrupted when the phone disconnected.

## [1.0.0] — 2026-12-28
### Added
- Complete modular Flutter architecture implementing all requirements from the PPTX presentation, VCET Sem 6 Report, and IEEE-style technical paper.
- Account authentication (Login, SignUp with Parent / Caregiver / Educator roles, Offline Demo Mode) with salted stretched SHA-256 local storage.
- **Pippo** vector penguin mascot onboarding & Sensory Comfort Initialization screen.
- **Home Hub** ("Your Tasks for Today") with daily streak banner, adaptive recommended task, daily goal progress, and 8 pastel module tiles.
- Full curriculum modules: Alphabets (A–Z), Numbers (1–10 with dot counting), Shapes (6), Pre-Writing Lines (6), Poems (5 with TTS line highlighting), Voice Preferences (Female/Male + rate/volume), Colors & Matching Games (Color Match, Adaptive Memory Match, Word Match), and Calm Break 4-4-4 breathing corner.
- **4-Stage Hierarchical Learning Shell** (Recognize → Guided Trace → Freehand Write → Match & Associate) with normalized `300×300` coordinate-based tracing evaluator closing the Report Sec. 3.4 threshold gap.
- Gamification engine with daily streaks, persistent stars, and 8 unlockable milestone badges.
- Parent-gated **Guardian Dashboard** with custom-painted mastery charts, weak-item alerts, task pinning, multi-child profile management, sensory settings, screen-time break alerts, daily schedules, and JSON progress export.
- Offline-first **SQLite** database paired with optional **Firebase Auth + Cloud Firestore** sync adapter and hardened owner-scoped `firestore.rules`.
- Pure-Dart unit tests covering tracing accuracy thresholds, adaptive recommendations, streaks, badges, and password hashing.
- Proprietary `LICENSE`, `README.md`, `docs/DEVELOPMENT_PLAN.md`, `docs/ARCHITECTURE.md`, and `docs/ITERATION_LOGS.md`.

### Deployment Preparation
- Added Android release-signing support through an optional `android/key.properties` file.
- Added a dedicated Android release guide for keystore creation, signing, APK verification, and Play Store preparation.
- Android builds continue to work with the debug signing fallback before a production keystore is supplied.
