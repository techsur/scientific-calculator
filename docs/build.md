# Build Guide

All commands in this file must be run from the repository root:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

## Before Any Build

Run:

```powershell
flutter pub get
flutter analyze
flutter test
```

## Run On Device Or Emulator

Free flavor:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter run --flavor free -t lib/main_free.dart
```

Paid flavor:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter run --flavor paid -t lib/main_paid.dart
```

Fallback free entrypoint without Android flavor selection:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter run -t lib/main_free.dart
```

## Android Debug APK

Use APK when you want a file you can install directly on a device.

Free flavor:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter build apk --debug --flavor free -t lib/main_free.dart
```

Paid flavor:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter build apk --debug --flavor paid -t lib/main_paid.dart
```

Output folder:

```text
C:\Codes\Codex\scientific-calculator\build\app\outputs\flutter-apk\
```

## Android Release APK

Use release APK for direct install/share outside the Play Store during testing.

Free flavor:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter build apk --release --flavor free -t lib/main_free.dart
```

Paid flavor:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter build apk --release --flavor paid -t lib/main_paid.dart
```

Output folder:

```text
C:\Codes\Codex\scientific-calculator\build\app\outputs\flutter-apk\
```

## Android Release App Bundle

Use AAB when uploading to Google Play. `flutter build appbundle` will always produce `.aab`, not `.apk`.

Free flavor:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter build appbundle --flavor free -t lib/main_free.dart --release
```

Paid flavor:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter build appbundle --flavor paid -t lib/main_paid.dart --release
```

Output folder:

```text
C:\Codes\Codex\scientific-calculator\build\app\outputs\bundle\
```

Release signing still needs final package-owner configuration before store release.

## iOS Release IPA

Run on macOS from the repo root after opening/signing the iOS project in Xcode:

```bash
cd /path/to/scientific-calculator
flutter build ipa --flavor free -t lib/main_free.dart --release
flutter build ipa --flavor paid -t lib/main_paid.dart --release
```

Windows cannot produce iOS IPA builds.

## Clean Build

Run from the repo root:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter clean
flutter pub get
flutter analyze
flutter test
```

## Verified Build Notes

On 2026-05-02, the free Android release APK built successfully from the repo root:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter build apk --release --flavor free -t lib/main_free.dart
```

Output:

```text
C:\Codes\Codex\scientific-calculator\build\app\outputs\flutter-apk\app-free-release.apk
```

If the app closes immediately after install, rebuild from the latest source and reinstall this APK. The startup path is designed to show the Flutter UI even if local storage or ad initialization fails on a specific device.

The APK was rebuilt after the dense calculator UI redesign on 2026-05-02:

```text
C:\Codes\Codex\scientific-calculator\build\app\outputs\flutter-apk\app-free-release.apk
```

The free Android release APK was rebuilt after calculator utility features on 2026-05-07:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter build apk --release --flavor free -t lib/main_free.dart
```

Output:

```text
C:\Codes\Codex\scientific-calculator\build\app\outputs\flutter-apk\app-free-release.apk
```

Launch-crash fix applied on 2026-05-02:

- Android namespace/application IDs use `com.yourcompany.hitechscientificcalculator`.
- `MainActivity.kt` now uses the matching Kotlin package:
  `com.yourcompany.hitechscientificcalculator`.
- If an older APK was installed before this fix, uninstall it from the phone before installing the new APK.

The free Android release app bundle also built successfully:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter build appbundle --flavor free -t lib/main_free.dart --release
```

Output:

```text
C:\Codes\Codex\scientific-calculator\build\app\outputs\bundle\freeRelease\app-free-release.aab
```

The Java obsolete source/target value `8` warnings are non-blocking and do not prevent APK installation or launch.
