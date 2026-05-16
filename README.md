# HiTech Scientific Calculator

Offline Flutter scientific calculator and graphing app with free and paid flavors.

## Important Locations

- Repository root: `C:\Codes\Codex\scientific-calculator`
- Startup guide: `STARTUP.md`
- Feature list: `docs/features.md`
- Build guide: `docs/build.md`
- Command reference: `docs/commands.md`
- Machine-readable config: `project.config.json`
- AI memory: `docs/ai-memory/`

## Quick Start

Run from the repository root:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter pub get
flutter analyze
flutter test
```

Run free app:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter run --flavor free -t lib/main_free.dart
```

Run paid app:

```powershell
cd C:\Codes\Codex\scientific-calculator
flutter run --flavor paid -t lib/main_paid.dart
```

## Build

Use `docs/build.md` for Android and iOS build commands, output folders, and known build notes.
