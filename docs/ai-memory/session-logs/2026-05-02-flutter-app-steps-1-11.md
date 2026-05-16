# Session Log - 2026-05-02

## Goal

Build the HiTech Scientific Calculator app step by step from the clean Codex plan.

## Changes Made

- Created a Flutter app in the repo root with Android and iOS platforms.
- Added Riverpod, GoRouter, Hive, math_expressions, SharedPreferences, Google Mobile Ads, launcher icon, splash, and lint dependencies.
- Implemented app bootstrap with `main_free.dart`, `main_paid.dart`, `AppConfig`, router, and theme.
- Built calculator engine, state controller, scientific calculator UI, and tests.
- Added Hive-backed history storage and grouped searchable history UI.
- Added graphing engine, CustomPainter graph canvas, pan/zoom/reset, and multi-function graph management.
- Added offline unit converter with categories, instant conversion, search, favorites storage, and tests.
- Added persistent settings with theme, precision, haptics, save history, separators, clear history, reset, and free-version ads info.
- Configured Android free/paid product flavors.
- Added monetization architecture, free-only ad initialization, adaptive banner component, and Android test ad metadata.
- Updated code-review graph wrapper to include Flutter paths.

## Verification

- `flutter analyze` passed.
- `flutter test` passed with 12 tests.
- `npm run deps:cruise` passed.
- `graphify update .` rebuilt 330 nodes and 350 edges.
- `code-review-graph build --repo . --skip-flows` indexed 52 files, 253 nodes, and 1285 edges.

## Notes

- Free Android release bundle was later confirmed successful with `flutter build appbundle --flavor free -t lib/main_free.dart --release`.
- Output: `build\app\outputs\bundle\freeRelease\app-free-release.aab`.
- Free Android release APK was later confirmed successful with `flutter build apk --release --flavor free -t lib/main_free.dart`.
- Output: `build\app\outputs\flutter-apk\app-free-release.apk`.
- Java obsolete source/target value `8` warnings were suppressed in Gradle for cleaner Android build output.
- Startup was hardened so Hive box opening and Google Mobile Ads initialization are non-fatal; the app should render UI even if either fails on a device.
- Android release manifest now includes `INTERNET` and `ACCESS_NETWORK_STATE` permissions for ad-supported free builds.
- Launch crash root cause was likely Android package mismatch: `MainActivity.kt` was still under generated `com.example...` while namespace/application IDs had been changed. It was moved to `com.yourcompany.hitechscientificcalculator`.
- Calculator UI was redesigned with an original dense scientific keypad, pale display panel, pro-upgrade banner, and first-run key-title style dialog.
- Latest free release APK after UI redesign: `build\app\outputs\flutter-apk\app-free-release.apk`.
- Calculator fullscreen visibility was fixed so the lower keypad rows fit above Android system navigation on phone screens.
- The calculator tab now hides the app bottom navigation bar, display height is adaptive, and key tiles compress from available height.
- The calculator `MENU` key opens Graph, History, Converter, and Settings now that the bottom app navigation is hidden on the calculator surface.
- Rebuilt free release APK after visibility fix: `build\app\outputs\flutter-apk\app-free-release.apk`.

## Next Safe Step

Continue with Step 12 feature gates, then broaden tests for graph parsing and widget behavior.
