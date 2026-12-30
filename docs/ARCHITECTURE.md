# Architecture

## Summary

Pippo Learn is organized as a layered Flutter application with vertical feature folders. The structure is **Clean Architecture-inspired**, not a strict implementation of Clean Architecture: presentation screens currently read and update a shared `AppState`, and that coordinator uses data models and persistence services directly. This keeps the prototype navigable while leaving a clear direction for extracting use cases and repository interfaces as the project grows.

```text
lib/
├── core/       Shared app infrastructure and reusable UI
├── domain/     Learning, tracing, gamification, and device-audio logic
├── data/       Models, local/remote persistence, shared app state, seed data
└── features/   User-facing flows grouped by capability
```

## Layer responsibilities

### `core/`

Contains app-wide presentation and infrastructure that does not belong to one screen: route names, theme tokens, app metadata, validation and security helpers, and reusable widgets. Feature folders may depend on `core/`; it should not import feature screens.

### `domain/`

Contains focused logic that can be reasoned about separately from screen layout:

- `tracing/` normalizes and scores learner strokes against seeded paths.
- `adaptive/` selects suggested tasks and adjusts memory-game difficulty.
- `gamification/` calculates streaks and badge eligibility.
- `audio/` wraps platform text-to-speech and speech-recognition plugins.

The audio wrappers are platform-facing services, not pure domain rules.

### `data/`

Contains persistence models and adapters:

- `local/` initializes SQLite and provides authentication and learning DAOs.
- `remote/` contains the optional Firebase Auth / Firestore integration.
- `seed/` provides the curriculum and reference stroke paths.
- `repositories/app_state.dart` is the current application-state coordinator. It connects screens to local and remote services and is the main coupling point to reduce in a future architecture refactor.

### `features/`

Contains learner, guardian, and account screens, plus widgets used only by a feature. A feature can use shared widgets and state, but feature-to-feature imports should be avoided where possible.

## Current data flow

1. `main.dart` configures Flutter and initializes `AppState`.
2. `AppState` initializes local storage, loads preferences and profiles, and makes app data available through Provider.
3. `app.dart` selects the initial route and applies active theme and motion preferences.
4. Feature screens read state and invoke state operations.
5. Local DAOs persist account, child, learning, and session data in SQLite.
6. When a maintainers' Firebase configuration is present, `FirebaseSyncService` can authenticate and synchronize supported data with Firestore. Firebase is not required to use the offline demo.
7. The guardian settings page calls `AppState.signOut`, clears the active local session, and returns to sign-in.

## Tracing flow

Reference paths are seeded in canonical coordinates. `TracingCanvas` collects learner input; `TracingEvaluator` compares normalized strokes with the reference and returns a result used by the learning flow.

The scoring modes award one to five stars while preserving the established three-star trace threshold:

- **Paper Exact:** five stars require average deviation at most `1.0` and coverage at least `0.90`; four stars require at most `2.0` and coverage at least `0.82`; three stars retain the `4.0` deviation and `0.72` coverage thresholds. Attempts at most `20.0` with coverage at least `0.45` earn two stars; other sincere attempts earn one star.
- **Easy, Adaptive, and Standard:** scale these precision tiers to the selected tolerance. Adaptive behavior also uses recent attempts.

Other completed activities use accuracy or effort-based thresholds to award the same one-to-five-star range. Guardian mastery recommendations use four stars as the mastery threshold. Existing SQLite ratings remain valid and are not migrated.

Exact values and edge cases are covered by `test/tracing_evaluator_test.dart`. The algorithm provides educational feedback only; it is not a clinical assessment.

## Persistence and privacy

- SQLite is the default local store. Firebase is optional.
- Local authentication data is handled by the local auth DAO and `SecurityUtils`; password material is not part of the Firestore account model.
- Firebase credentials, Android signing material, and SDK-local paths must remain outside version control.
- The repository includes Firestore rules and indexes, but maintainers must review and deploy them to their own Firebase project before using real data.
- Speech recognition uses a device service. Its network and retention behavior depends on the Android/device configuration; see the platform privacy notice before enabling it for a learner.

## Folder map and extension points

The complete source-file index is in [REPOSITORY_MAP.md](REPOSITORY_MAP.md). New behavior should follow these boundaries:

1. Put a reusable business rule in `domain/` and add a focused unit test.
2. Put a persistence operation behind the appropriate DAO or service in `data/`.
3. Keep screen and interaction code inside the relevant `features/` folder.
4. Move a shared widget or app-wide concern into `core/` only when more than one feature needs it.

For stricter Clean Architecture boundaries, the next incremental improvement is to introduce domain entities/use-case interfaces for high-change flows, then have `AppState` delegate to them rather than directly orchestrating DAOs and remote services. Avoid a large-scale rewrite until tests and product needs justify it.
