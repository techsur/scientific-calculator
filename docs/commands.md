# Project Commands

Run these from the repository root. For a shorter onboarding path, start with `STARTUP.md`. Build-specific commands live in `docs/build.md`. The machine-readable command inventory is `project.config.json`.

Repository root:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

## Setup

Run from:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

```powershell
npm install
flutter pub get
python -m venv venv
.\venv\Scripts\python.exe -m pip install --upgrade pip
.\venv\Scripts\python.exe -m pip install graphifyy code-review-graph
```

## Verify

Run from:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

```powershell
flutter analyze
flutter test
npm run deps:cruise
```

## Run

Run from:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

```powershell
flutter run --flavor free -t lib/main_free.dart
flutter run --flavor paid -t lib/main_paid.dart
flutter run -t lib/main_free.dart
```

## Build

Run from:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

See `docs/build.md` for output folders and notes.

```powershell
flutter build apk --debug --flavor free -t lib/main_free.dart
flutter build apk --debug --flavor paid -t lib/main_paid.dart
flutter build apk --release --flavor free -t lib/main_free.dart
flutter build apk --release --flavor paid -t lib/main_paid.dart
flutter build appbundle --flavor free -t lib/main_free.dart --release
flutter build appbundle --flavor paid -t lib/main_paid.dart --release
flutter build ipa --flavor free -t lib/main_free.dart --release
flutter build ipa --flavor paid -t lib/main_paid.dart --release
```

## Windows PowerShell

Run from:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

```powershell
& .\scripts\windows\graphify\graphify.ps1 --help
& .\scripts\windows\graphify\graphify.ps1 update .
& .\scripts\windows\code-review-graph\code-review-graph.ps1 build --repo . --skip-flows
& .\scripts\windows\code-review-graph\code-review-graph.ps1 status --repo .
& .\scripts\windows\graphviz\render-dot.ps1 -InputPath graph.dot -OutputPath graph.svg
lean-ctx -c "Get-ChildItem -Recurse -File"
```

## npm Scripts

Run from:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

```powershell
npm run deps:cruise
npm run deps:dot
npm run deps:svg
npm run build:apk:free
npm run build:apk:paid
npm run build:aab:free
npm run build:aab:paid
npm run ctx -- "Get-ChildItem -Recurse -File"
npm run graphify
npm run graphify:build
npm run graphviz:version
npm run review:graph
```

## AI Memory Update

Run from:

```powershell
cd C:\Codes\Codex\scientific-calculator
```

```powershell
& .\scripts\windows\graphify\graphify.ps1 update .
& .\scripts\windows\code-review-graph\code-review-graph.ps1 update --repo . --skip-flows
```
