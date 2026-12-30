# Firebase Setup Guide (Optional Cloud Sync)

**Pippo Learn** runs completely **offline out of the box** using local SQLite. Follow this guide when you are ready to connect your own Firebase project for cloud authentication and real-time Firestore sync.

## 1. Create a Firebase Project
1. Open the [Firebase Console](https://console.firebase.google.com/) and create a new project (e.g., `pippo-learn`).
2. Enable **Authentication → Sign-in method → Email/Password**.
3. Create a **Cloud Firestore** database.

## 2. Register Your Android App
1. In Firebase Console → **Project Settings → Add app → Android**.
2. Use package name: `com.vcet.pippo_learn` (or your custom `applicationId`).
3. Download `google-services.json` and place it at:
   ```text
   android/app/google-services.json
   ```
   *(Already excluded in `.gitignore` so your keys are never committed to GitHub.)*

## 3. Deploy Security Rules & Indexes
Install Firebase CLI (`npm install -g firebase-tools`), sign in, and deploy:
```bash
firebase login
firebase use --add
firebase deploy --only firestore:rules,firestore:indexes
```

## 4. Verify in App
Rebuild and launch Pippo Learn:
```bash
flutter run
```
On the **Login Screen** and inside **Guardian Dashboard → Progress**, the status pill reports whether local SQLite mode or Firebase cloud sync is active.

All child profiles, progress, immutable attempt logs, badges, schedules, and session rollups will sync automatically while staying offline-resilient via SQLite. Deploy the included Firestore rules whenever they change; the current rules support lesson ratings from zero to five stars and attempt ratings from one to five stars.
