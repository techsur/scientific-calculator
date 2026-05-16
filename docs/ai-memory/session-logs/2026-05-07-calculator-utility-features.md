# Session Log - 2026-05-07

## Goal

Continue app feature development and create a dedicated feature-list document.

## Changes Made

- Added `docs/features.md` as the canonical implemented/planned feature inventory.
- Linked the feature list from `README.md` and `STARTUP.md`.
- Added calculator session state for last answer, memory register, and momentary shift mode.
- Wired visible keypad actions for inverse trig, cube power, cube root shortcut, `10^x`, `e^x`, answer recall, percent, factorial, `abs`, memory store/recall/add/subtract, fraction conversion, DMS conversion, and random value input.
- Made calculator output formatting honor decimal precision, scientific notation, and thousands-separator settings.
- Added tests for answer recall, percent, factorial, memory, formatting settings, fraction conversion, DMS conversion, and random input.
- Updated architecture and decision notes for session-scoped memory and controller-level utility helpers.

## Verification

- `dart format lib/features/calculator/presentation/calculator_state.dart lib/features/calculator/presentation/calculator_controller.dart lib/features/calculator/presentation/calculator_display.dart lib/features/calculator/presentation/calculator_button.dart lib/features/calculator/presentation/calculator_keypad.dart test/calculator_controller_test.dart`
- `flutter test`
- `flutter analyze`
- `npm run deps:cruise`
- `scripts/windows/graphify/graphify.ps1 update .`
- `scripts/windows/code-review-graph/code-review-graph.ps1 update --repo . --skip-flows`
- `flutter build apk --release --flavor free -t lib/main_free.dart`

Fresh APK:

```text
C:\Codes\Codex\scientific-calculator\build\app\outputs\flutter-apk\app-free-release.apk
```

## Next Safe Step

Continue with graph-expression parsing tests or matrix tools.
