# Product Requirements Document (PRD)

**Product:** Pippo Learn  
**Status:** Implemented educational prototype; requirements include current behavior and explicit validation gaps  
**Updated:** 2026-12-30

## 1. Product summary

Pippo Learn is an Android-first, offline-first learning-practice app for young children. It offers short activities in early literacy, numbers, shapes, pre-writing, poems, and matching. A guardian can configure sensory preferences and review practice information.

The product is intended to support practice at home or in a learning setting. It does not diagnose, treat, or replace an educator, clinician, or caregiver.

## 2. Problem statement

Children differ in communication, sensory preferences, motor skills, interests, and pace. A one-size-fits-all digital activity can be difficult to use when it offers only one presentation style, provides little control over sound or motion, or assumes continuous internet access. Guardians also need a straightforward way to configure activities and understand what has been practiced.

Pippo Learn addresses this as a product-design problem: provide predictable, adjustable, low-distraction practice and keep progress available locally. Whether this approach improves learner comfort, engagement, or learning outcomes is an open research question.

## 3. Users and stakeholders

These are role descriptions for product design, not research-derived personas.

| Role | Need |
| --- | --- |
| Child learner | Activities with clear steps, adjustable guidance, and room to pause or repeat. |
| Parent or guardian | A simple way to set up a profile, choose sensory preferences, and review practice. |
| Educator or caregiver | A lightweight supplementary activity that can be used without requiring a cloud account. |
| Maintainer | A reproducible Flutter project with documented setup, tests, and no committed credentials. |

## 4. Product goals

1. Make a local demo available without login or Firebase setup.
2. Offer short activities across several foundational learning areas.
3. Give the learner a predictable progression from recognition to practice and matching.
4. Let a guardian configure motion, contrast, voice, and tracing difficulty.
5. Persist profiles and progress locally, with cloud sync as an optional extension.
6. Make the source and contribution surface understandable to a new developer.

## 5. Non-goals

- Diagnosing autism or measuring a child's clinical development.
- Replacing individualized education, therapy, or human interaction.
- Claiming a specific teaching method works for all autistic children.
- Advertising, behavioral profiling, location tracking, or monetizing child data.
- Requiring Firebase or an internet connection for the offline demo.
- Claiming research validation before a study has been conducted.

## 6. Main user journeys

### First use

1. Open the app and choose the offline demo or create a guardian account.
2. Create a child profile and choose sensory and tracing preferences.
3. Arrive at the learner home, where a suggested task and learning modules are available.

### Learning practice

1. Choose a curriculum item or suggested task.
2. Work through recognition/audio, guided tracing, freehand writing, and matching.
3. Receive a simple effort-oriented result and return to the module or home.

### Guardian review

1. Pass the in-app parent gate.
2. View available progress summaries and settings.
3. Adjust preferences, profile details, or assigned practice.

## 7. Requirements

| ID | Requirement | Current state | Acceptance check |
| --- | --- | --- | --- |
| FR-01 | A learner can try the app without creating an account or configuring Firebase. | Implemented | A clean install can enter the offline demo and reach onboarding. |
| FR-02 | A guardian can create a local account and child profile. Child age selection starts at 5 years. | Implemented | Valid local account/profile data persists across app restart; profile age sliders default to and cannot go below 5. |
| FR-03 | A learner can browse alphabet, number, shape, line, poem, voice, and game activities. | Implemented | Each available module can be opened from the app UI. |
| FR-04 | Traceable lessons provide staged recognition, guided tracing, writing, and matching. | Implemented | A lesson exposes the stages and allows progression through the flow. |
| FR-05 | Tracing feedback is calculated from normalized input and a reference path. | Implemented | Evaluator tests cover scoring thresholds and representative stroke cases. |
| FR-06 | A guardian can adjust supported sensory preferences. | Implemented | Preferences update the app and persist as designed. |
| FR-07 | Local learning data is available without a network connection. | Implemented | Core demo and local learning flows remain usable offline. |
| FR-08 | Firebase Auth and Firestore can be enabled with maintainer-owned configuration. | Optional | No credential file is needed for offline builds; configured builds use the project rules. |
| FR-09 | The repository can be checked and tested from documented commands. | Implemented | `flutter analyze` and `flutter test` pass; GitHub Actions runs these checks. |
| FR-10 | Learners and guardians can complete key flows comfortably and understand controls. | Not validated | A consented usability study reports task completion, user feedback, and observed barriers. |
| FR-11 | A guardian can log out from Settings & Routine and return to sign-in, including when no child profile is active. | Implemented | The settings page shows Log Out at the top and navigates to sign-in after clearing the local session. |
| FR-12 | The app UI does not display copyright-holder names. | Implemented | Login and guardian progress screens show no copyright-holder names; legal attribution remains in repository materials. |
| FR-13 | Completed activities award one to five stars, with the rating shown consistently in learner and guardian progress. | Implemented | Tracing, games, poems, and calm activities award ratings in the shared range; local models and Firestore rules accept up to five stars. |
| FR-14 | The parent-gate multiplication question never has a product greater than 50. | Implemented | Generated questions use factors of at least 3 and their product is at most 50. |

## 8. Quality requirements

- **Accessibility and sensory control:** Respect configured reduced motion, contrast, and audio preferences; do not assume one configuration fits every learner.
- **Offline operation:** Local demo and core local storage must not depend on network availability.
- **Privacy:** Collect only data needed for the stated learning experience. Do not commit service credentials, signing keys, or real participant data.
- **Reliability:** Database schema changes must be versioned; local persistence and cloud sync failures should not silently appear as successful operations.
- **Maintainability:** Keep UI, persistence, and learning rules discoverable in the documented project layers.
- **Compatibility:** Android is the validated target. Other operating systems and device-specific speech behavior require separate verification.

## 9. Safety and privacy requirements

- Describe the app as an educational practice tool, never as a diagnosis or treatment.
- Obtain guardian permission and child assent before any research or real-world usability study involving children.
- Avoid collecting identifiable learner data in research notes or screenshots.
- Keep Firebase configuration, signing credentials, and production data out of public source control.
- Review platform speech-recognition behavior before using voice input with a child.
- Make stopping, repeating, and changing preferences available without punitive language.

## 10. Success measures to evaluate

The following are proposed measures, not achieved results:

- First-run completion: proportion of test participants who can reach a learning activity without facilitator intervention.
- Task usability: completion and error patterns for onboarding, starting a lesson, changing sensory settings, and finding a progress summary.
- Learner comfort: participant- and guardian-reported comfort, including whether a learner chooses to pause or stop.
- Technical quality: analysis/test results, crash-free sessions during a bounded pilot, and persistence across offline restarts.
- Privacy readiness: documented consent flow, data inventory, retention plan, and review of Firebase rules before collecting real learner data.

Do not treat stars, session duration, or task completion as proof of learning or developmental progress.

## 11. Risks and open questions

- Does the current visual density, text size, or mascot animation work for the intended learner group?
- Which sensory controls should be adjustable by a guardian, a learner, or both?
- Do the tracing thresholds give useful feedback across different motor abilities and screen sizes?
- What data should sync to Firebase, and what conflict-resolution behavior is appropriate?
- How should schedules and reminders behave across Android versions and permission settings?
- What language, curriculum, and regional accessibility needs should be supported first?

## 12. Delivery and validation sequence

1. Keep offline onboarding, lessons, persistence, and analysis/tests stable.
2. Conduct formative review with autistic adults, caregivers, and educators before testing with children.
3. Test prototypes with appropriate guardian consent and child assent; revise interaction and sensory controls.
4. Review privacy, security rules, speech recognition, and data retention before a pilot with real learner data.
5. Evaluate educational outcomes only with a suitable study design and qualified review.

See [USER_RESEARCH.md](USER_RESEARCH.md) for the evidence basis and proposed research protocol.
