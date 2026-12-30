# Android Release and Deployment Guide

The project is an Android-first Flutter application. It currently uses a debug signing fallback for local development and CI; a private production keystore is required before distribution.

## 1. Prerequisites

- Flutter SDK 3.50.4 or a compatible stable 3.x release
- JDK 17
- Android SDK Platform and Build Tools
- Android SDK command-line tools
- A private release keystore owned by the project maintainers

Flutter 3.50.4 requires Android NDK `28.2.13676358` for this project. Install it with Android Studio's SDK Manager, or with the Android CLI:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\cmdline-tools\latest\bin\android.exe" --sdk="$env:LOCALAPPDATA\Android\Sdk" sdk install ndk/28.2.13676358
```

The newer Android CLI uses slash-separated package paths such as `ndk/28.2.13676358`. Do not use the legacy `sdkmanager --install "ndk;28.2.13676358"` syntax with this CLI version; it may incorrectly report the package as missing.

## 2. Create a Release Keystore

Run this command and retain the passwords and keystore securely:

```powershell
keytool -genkey -v -keystore pippo-learn-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias pippo_learn
```

Do not commit the keystore or `android/key.properties`.

## 3. Configure Release Signing

Place the keystore outside source control or in `android/app/` and create `android/key.properties`:

```properties
storePassword=<release-store-password>
keyPassword=<release-key-password>
keyAlias=pippo_learn
storeFile=../pippo-learn-release.jks
```

`storeFile` is resolved from the `android/` directory. With both the keystore and `key.properties` present, Gradle automatically uses the release signing configuration. Without them, it falls back to debug signing for local or CI verification.

## 4. Build APKs

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

Split APKs are written under:

```text
build/app/outputs/flutter-apk/
```

## 5. Build an App Bundle

For Google Play distribution:

```powershell
flutter build appbundle --release
```

The AAB is written under:

```text
build/app/outputs/bundle/release/
```

## 6. Verification

Before distribution:

- Confirm the package name is `com.vcet.pippo_learn`.
- Test login and demo mode.
- Test tracing with a finger and stylus.
- Verify TTS voice selection and playback.
- Confirm child profiles and progress persist after app restart.
- Test the parent gate and guardian dashboard.
- Test reduced motion and high contrast.
- Test on at least one Android 6.0/SDK 23 device.
- Test with Firebase credentials and in completely offline mode.
- Verify the release APK signature with `apksigner`.

## 7. Firebase Distribution

Firebase is optional. Add `android/app/google-services.json` only to a build that is intentionally using cloud Authentication and Firestore. Follow [FIREBASE_SETUP.md](FIREBASE_SETUP.md) and deploy the repository rules before accepting real child data.
