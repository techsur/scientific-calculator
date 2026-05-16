# Startup

Use this file when opening the repo on a new machine, in a new AI session, or after a gap.

## 1. Prerequisites

Install tools first, then open PowerShell anywhere and verify:

```powershell
git --version
flutter --version
dart --version
node --version
npm --version
python --version
dot -V
lean-ctx --version
```

## 2. First-Time Setup

Run from the repository root folder:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

Then run:

```powershell
npm install
flutter pub get
python -m venv venv
.\venv\Scripts\python.exe -m pip install --upgrade pip
.\venv\Scripts\python.exe -m pip install graphifyy code-review-graph
```

## 3. Verify The App

Run from:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

Commands:

```powershell
flutter analyze
flutter test
npm run deps:cruise
```

## 4. Run Locally

Run from:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

Free version:

```powershell
flutter run --flavor free -t lib/main_free.dart
```

Paid version:

```powershell
flutter run --flavor paid -t lib/main_paid.dart
```

Without Android flavors, use the default free entrypoint:

```powershell
flutter run -t lib/main_free.dart
```

## 5. Build

Detailed build instructions live in `docs/build.md`.

Run from:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

For direct install/share, build APK:

```powershell
flutter build apk --release --flavor free -t lib/main_free.dart
flutter build apk --release --flavor paid -t lib/main_paid.dart
```

For Google Play upload, build AAB:

```powershell
flutter build appbundle --release --flavor free -t lib/main_free.dart
flutter build appbundle --release --flavor paid -t lib/main_paid.dart
```

## 6. AI Memory Update

Run after meaningful code changes from:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

Commands:

```powershell
.\scripts\windows\graphify\graphify.ps1 update .
.\scripts\windows\code-review-graph\code-review-graph.ps1 update --repo . --skip-flows
```

Then update:

- `docs/ai-memory/pending-work.md`
- `docs/ai-memory/decisions.md`, if a durable decision changed
- `docs/ai-memory/session-logs/`, for handoff notes

## 7. Project Config

The command inventory lives in `project.config.json`. Use it as the single machine-readable source for setup, run, build, test, and graph-memory commands.

## 8. Feature Inventory

The implemented and planned app features are tracked in:

```text
C:\Codes\Codex\scientific-calculator\docs\features.md
```
