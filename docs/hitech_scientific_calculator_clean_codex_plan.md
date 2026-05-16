# HiTech Scientific Calculator — Clean Codex Build Plan

This is a clean, original implementation handoff for building an offline scientific calculator and graphing app from scratch. It contains no competitor app names, no copied branding references, and no external product references. Build an original app using the names below only.

## Final App Names

### Free / Ads Version

**HiTech Scientific Calculator**

### Paid Version

**HiTech Scientific Calculator Pro**

## Product Goal

Build a premium offline scientific calculator for Android and iOS. The app should work without a backend and support scientific calculations, graphing, calculation history, unit conversion, settings, and future advanced math tools.

Use **one Flutter codebase** with **two build flavors**:

1. **HiTech Scientific Calculator** — free version with ads.
2. **HiTech Scientific Calculator Pro** — paid-before-download version with no ads.

Do not create two separate projects.

---

# 1. Tech Stack

| Area | Technology |
|---|---|
| App framework | Flutter |
| Language | Dart |
| State management | Riverpod |
| Navigation | GoRouter |
| Local storage | Hive + Hive Flutter |
| Settings storage | SharedPreferences or Hive |
| Calculator parser | math_expressions initially |
| Graph rendering | Flutter CustomPainter / Canvas |
| Ads | google_mobile_ads, free flavor only |
| Backend | None |
| Monetization | Flutter flavors: free and paid |
| Testing | flutter_test |

## Why This Stack

Flutter is suitable for this app because it needs custom UI, smooth graph rendering, gestures, offline performance, and consistent Android/iOS design.

Use `CustomPainter` for graphing instead of a normal chart package because a scientific graphing calculator needs custom axes, grid rendering, zoom, pan, discontinuity handling, multiple functions, and touch interactions.

---

# 2. Architecture Rules

Use feature-based clean architecture.

```txt
lib/
  main_free.dart
  main_paid.dart

  app/
    app.dart
    app_config.dart
    router.dart
    theme.dart

  core/
    constants/
    errors/
    extensions/
    utils/
    widgets/

  features/
    calculator/
      domain/
      data/
      presentation/

    graphing/
      domain/
      data/
      presentation/

    history/
      domain/
      data/
      presentation/

    converter/
      domain/
      data/
      presentation/

    settings/
      domain/
      data/
      presentation/

    monetization/
      domain/
      data/
      presentation/
```

## Main Rule

```txt
Calculator engine, graph engine, history, converter, settings = shared code.

Ads, app name, package ID, premium flags = flavor-specific config.
```

---

# 3. Create Project From Scratch

Run these commands first.

```bash
flutter create hitech_scientific_calculator
cd hitech_scientific_calculator
```

Add dependencies:

```bash
flutter pub add flutter_riverpod go_router hive hive_flutter math_expressions intl shared_preferences collection
flutter pub add google_mobile_ads
flutter pub add flutter_launcher_icons flutter_native_splash --dev
flutter pub add flutter_lints --dev
```

Create folders:

```bash
mkdir -p lib/app
mkdir -p lib/core/constants lib/core/errors lib/core/extensions lib/core/utils lib/core/widgets
mkdir -p lib/features/calculator/domain lib/features/calculator/data lib/features/calculator/presentation
mkdir -p lib/features/graphing/domain lib/features/graphing/data lib/features/graphing/presentation
mkdir -p lib/features/history/domain lib/features/history/data lib/features/history/presentation
mkdir -p lib/features/converter/domain lib/features/converter/data lib/features/converter/presentation
mkdir -p lib/features/settings/domain lib/features/settings/data lib/features/settings/presentation
mkdir -p lib/features/monetization/domain lib/features/monetization/data lib/features/monetization/presentation
```

---

# 4. Codex Master Prompt

Paste this into Codex before starting implementation:

```txt
You are building an original Flutter offline scientific calculator and graphing app.

Important rules:
- Do not copy any existing app UI, branding, icon, name, content, layout, or proprietary behavior.
- Do not mention competitor names inside code comments, app text, package names, documentation, screenshots, metadata, or UI.
- Build an original product using only these app names:
  1. HiTech Scientific Calculator
  2. HiTech Scientific Calculator Pro
- No backend.
- All calculations, history, settings, graphing, and unit conversion must work offline.
- Use one Flutter codebase with two flavors:
  1. free: HiTech Scientific Calculator, ads enabled
  2. paid: HiTech Scientific Calculator Pro, ads disabled
- Architecture must be clean, modular, testable, and scalable.

Tech stack:
- Flutter
- Dart
- Riverpod
- GoRouter
- Hive for local storage
- math_expressions for initial expression parsing
- CustomPainter for graphing
- google_mobile_ads only for the free flavor

Create production-quality code with strong separation between domain, data, and presentation layers.
```

---

# 5. Step 1 — App Bootstrap

Codex prompt:

```txt
Create the app bootstrap files.

Files to create:
- lib/main_free.dart
- lib/main_paid.dart
- lib/app/app.dart
- lib/app/app_config.dart
- lib/app/router.dart
- lib/app/theme.dart

Requirements:
- main_free.dart starts the app with AppConfig.free()
- main_paid.dart starts the app with AppConfig.paid()
- AppConfig should include:
  - appName
  - packageType: free or paid
  - adsEnabled
  - paidFeaturesEnabled
- Free config:
  - appName: HiTech Scientific Calculator
  - adsEnabled: true
  - paidFeaturesEnabled: false
- Paid config:
  - appName: HiTech Scientific Calculator Pro
  - adsEnabled: false
  - paidFeaturesEnabled: true
- Use ProviderScope from Riverpod.
- Use GoRouter.
- Create bottom navigation with:
  - Calculator
  - Graph
  - History
  - Converter
  - Settings
- Use a polished dark theme by default.
- Support light/dark/system theme later.
```

Run:

```bash
flutter analyze
flutter test
```

---

# 6. Step 2 — Calculator Engine

Codex prompt:

```txt
Build the calculator engine.

Create:
- lib/features/calculator/domain/angle_mode.dart
- lib/features/calculator/domain/calculation_result.dart
- lib/features/calculator/domain/calculator_engine.dart
- test/calculator_engine_test.dart

Requirements:
- Support:
  - addition, subtraction, multiplication, division
  - modulo
  - powers
  - parentheses
  - sin, cos, tan
  - asin, acos, atan
  - sqrt
  - log base 10
  - natural log
  - abs
  - pi
  - e
- Support degree and radian mode.
- Support expression cleanup for symbols such as × and ÷.
- Return clean errors for:
  - empty input
  - invalid expression
  - divide by zero
  - unsupported function
  - invalid domain, such as sqrt(-1) in real-number mode
- Use math_expressions package for now.
- Keep the engine abstract enough so it can be replaced later by a custom parser.
- Add unit tests for at least 25 expressions.
```

Run:

```bash
flutter test
flutter analyze
```

---

# 7. Step 3 — Calculator State Management

Codex prompt:

```txt
Create calculator state management using Riverpod.

Files:
- lib/features/calculator/presentation/calculator_controller.dart
- lib/features/calculator/presentation/calculator_state.dart

Requirements:
- Track current expression.
- Track evaluated result.
- Track angle mode.
- Track error state.
- Track live result preview.
- Support actions:
  - inputDigit
  - inputOperator
  - inputFunction
  - inputConstant
  - delete
  - clear
  - evaluate
  - toggleAngleMode
- Save successful calculations to history repository.
- Keep business logic out of widgets.
```

Run:

```bash
flutter analyze
```

---

# 8. Step 4 — Calculator UI

Codex prompt:

```txt
Create a modern scientific calculator screen.

Files:
- lib/features/calculator/presentation/calculator_screen.dart
- lib/features/calculator/presentation/calculator_display.dart
- lib/features/calculator/presentation/calculator_keypad.dart
- lib/features/calculator/presentation/calculator_button.dart

Requirements:
- Original premium dark UI.
- Large expression display.
- Smaller live result preview.
- Scientific keypad.
- Buttons:
  - 0-9
  - decimal
  - +, -, ×, ÷
  - %, ^, parentheses
  - sin, cos, tan
  - asin, acos, atan
  - log, ln, sqrt, abs
  - pi, e
  - DEL, AC, =
- Degree/radian toggle.
- Long expression horizontal scrolling.
- Responsive layout for small phones, large phones, and tablets.
- Haptic feedback should respect the setting stored in settings.
- Do not show ads on the calculator screen while typing.
```

Run:

```bash
flutter run -t lib/main_free.dart
```

---

# 9. Step 5 — History Storage

Codex prompt:

```txt
Create offline calculation history.

Files:
- lib/features/history/domain/history_item.dart
- lib/features/history/data/history_repository.dart
- lib/features/history/presentation/history_screen.dart

Requirements:
- Use Hive.
- Store:
  - expression
  - result
  - timestamp
  - angle mode
- Show history grouped by date.
- Tap history item to reuse expression in calculator.
- Swipe to delete.
- Clear all button.
- Search history.
- Respect setting: save history on/off.
- No backend.
```

Run:

```bash
flutter test
flutter analyze
```

---

# 10. Step 6 — Graphing Engine

Codex prompt:

```txt
Build a 2D graphing engine using CustomPainter.

Files:
- lib/features/graphing/domain/graph_expression.dart
- lib/features/graphing/domain/graph_viewport.dart
- lib/features/graphing/domain/graph_sample.dart
- lib/features/graphing/presentation/graph_controller.dart
- lib/features/graphing/presentation/graph_painter.dart
- lib/features/graphing/presentation/graph_screen.dart

Requirements:
- User can enter expressions such as:
  - y = sin(x)
  - y = x^2
  - y = log(x)
  - y = sqrt(x)
  - y = 1/x
- Strip optional "y =" before parsing.
- Use the calculator engine/parser where possible.
- Draw:
  - background
  - grid
  - x-axis
  - y-axis
  - axis labels
  - plotted function curve
- Support:
  - pinch zoom
  - pan
  - reset viewport
  - invalid expression message
- Avoid connecting graph points across discontinuities.
- Make sampling adaptive enough for common functions.
- Keep code clean and documented.
```

Run:

```bash
flutter analyze
flutter run -t lib/main_free.dart
```

---

# 11. Step 7 — Multi-Function Graphing

Codex prompt:

```txt
Extend the graphing feature to support multiple functions.

Requirements:
- User can add multiple graph expressions.
- Each expression can be enabled/disabled.
- Each expression has a display color.
- User can delete an expression.
- GraphPainter should draw all enabled functions.
- Store recent graph expressions locally.
- Keep graph rendering performant.
- Do not display ads while the user is interacting with the graph.
```

Run:

```bash
flutter analyze
```

---

# 12. Step 8 — Unit Converter

Codex prompt:

```txt
Create an offline unit converter.

Files:
- lib/features/converter/domain/unit_category.dart
- lib/features/converter/domain/unit_conversion.dart
- lib/features/converter/data/unit_converter_repository.dart
- lib/features/converter/presentation/converter_screen.dart

Categories:
- Length
- Area
- Volume
- Mass
- Temperature
- Time
- Speed
- Energy
- Pressure
- Data
- Angle

Requirements:
- Convert instantly while typing.
- Search units.
- Favorite conversions.
- Store favorites locally.
- No backend.
- Clean original premium UI.
```

Run:

```bash
flutter test
flutter analyze
```

---

# 13. Step 9 — Settings

Codex prompt:

```txt
Create settings feature.

Files:
- lib/features/settings/domain/app_settings.dart
- lib/features/settings/data/settings_repository.dart
- lib/features/settings/presentation/settings_screen.dart

Settings:
- Theme: system, dark, light
- Angle mode: degrees/radians
- Decimal precision
- Scientific notation on/off
- Haptic feedback on/off
- Save history on/off
- Show thousands separators on/off
- App version
- Clear history
- Reset settings

Free version only:
- Ads information section

Persist settings locally.
Use Riverpod providers.
```

Run:

```bash
flutter analyze
```

---

# 14. Step 10 — Android Free/Paid Flavor Setup

Codex prompt:

```txt
Configure Flutter flavors for Android.

Flavors:
1. free
2. paid

Requirements:
- free applicationId: com.yourcompany.hitechscientificcalculator.free
- paid applicationId: com.yourcompany.hitechscientificcalculator.pro
- free app name: HiTech Scientific Calculator
- paid app name: HiTech Scientific Calculator Pro
- free uses lib/main_free.dart
- paid uses lib/main_paid.dart
- free has adsEnabled = true
- paid has adsEnabled = false
- paidFeaturesEnabled = true in paid
- Configure Android Gradle files for the current Flutter project structure.
- Do not duplicate business logic.
- Keep all shared features in lib/features.
```

Run free version:

```bash
flutter run --flavor free -t lib/main_free.dart
```

Run paid version:

```bash
flutter run --flavor paid -t lib/main_paid.dart
```

---

# 15. Step 11 — Monetization Layer

Codex prompt:

```txt
Create monetization architecture.

Files:
- lib/features/monetization/domain/monetization_mode.dart
- lib/features/monetization/data/ads_service.dart
- lib/features/monetization/presentation/ad_gate.dart
- lib/features/monetization/presentation/adaptive_banner_ad.dart

Requirements:
- Ads only load if AppConfig.adsEnabled is true.
- Paid flavor must never initialize ads.
- Banner ads may show on:
  - History screen
  - Converter screen
  - Settings screen
- Do not show banner ads on calculator keypad screen.
- Do not show ads during graph gestures.
- Interstitial ads must be rate-limited.
- Use test ad unit IDs during development.
- Keep real ad unit IDs outside source code where possible.
- Add comments showing where production ad IDs should go.
```

Run:

```bash
flutter run --flavor free -t lib/main_free.dart
flutter run --flavor paid -t lib/main_paid.dart
```

Confirm:

```txt
Free version: ads system may initialize.
Paid version: ads system must not initialize.
```

---

# 16. Step 12 — Optional Feature Gates

Codex prompt:

```txt
Add a feature gating system.

Requirements:
- Create FeatureGate service.
- Feature gates should depend on AppConfig.
- Paid version:
  - all features enabled
  - no ads
- Free version:
  - ads enabled
  - optional limits:
    - max saved graph expressions: 3
    - max history items: 100
    - advanced matrix tools reserved for future
- UI should show upgrade message only if a feature is locked.
- Keep all limits configurable.
```

Recommendation:

```txt
First release:
- Free version: ads enabled, core features available.
- Paid version: no ads, all current features available.

Avoid locking too many core calculator features in the first release.
```

---

# 17. Step 13 — Testing

Codex prompt:

```txt
Add tests.

Requirements:
- Unit tests for calculator engine.
- Unit tests for unit converter.
- Unit tests for graph expression parsing.
- Widget test for calculator screen.
- Test invalid expressions.
- Test degree/radian behavior.
- Test free config enables ads.
- Test paid config disables ads.
```

Run:

```bash
flutter test
flutter analyze
```

---

# 18. Step 14 — App Icons and Splash

Codex prompt:

```txt
Configure app icon and splash setup.

Requirements:
- Prepare separate placeholder icons for free and paid flavors.
- Free icon should use the name HiTech Scientific Calculator.
- Paid icon should use the name HiTech Scientific Calculator Pro.
- Do not use competitor-like icon shapes, colors, or branding.
- Configure flutter_launcher_icons.
- Configure flutter_native_splash.
```

Run after assets are added:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

---

# 19. Step 15 — Quality Checklist

Before release, verify:

```txt
Calculator:
- Basic arithmetic works.
- Scientific functions work.
- Degree/radian toggle works.
- Invalid expressions show helpful messages.
- Long expressions scroll properly.

Graphing:
- y = sin(x) works.
- y = x^2 works.
- y = 1/x does not incorrectly connect discontinuities.
- Pinch zoom works.
- Pan works.
- Reset viewport works.

History:
- Saves successful calculations.
- Delete works.
- Clear all works.
- Search works.

Converter:
- Length conversion works.
- Temperature conversion works.
- Search works.
- Favorites work.

Settings:
- Theme setting works.
- Precision setting works.
- Haptic setting works.
- Save history on/off works.

Monetization:
- Free flavor initializes ads.
- Paid flavor never initializes ads.
- No ads on calculator typing screen.
- No ads during graph interaction.

Branding:
- Only the selected app names appear.
- No competitor names appear in code, docs, comments, UI, metadata, or assets.
```

Search the project to verify branding cleanliness:

```bash
# macOS/Linux
 grep -RIn "competitor\|clone\|copy\|inspired by\|reference app" lib android ios test pubspec.yaml || true

# Also manually search the whole project in your editor for any unwanted brand names.
```

---

# 20. Development Commands

Run free app:

```bash
flutter run --flavor free -t lib/main_free.dart
```

Run paid app:

```bash
flutter run --flavor paid -t lib/main_paid.dart
```

Run tests:

```bash
flutter test
```

Analyze code:

```bash
flutter analyze
```

Clean build:

```bash
flutter clean
flutter pub get
```

---

# 21. Release Build Commands

Android free app:

```bash
flutter build appbundle --flavor free -t lib/main_free.dart --release
```

Android paid app:

```bash
flutter build appbundle --flavor paid -t lib/main_paid.dart --release
```

iOS free app:

```bash
flutter build ipa --flavor free -t lib/main_free.dart --release
```

iOS paid app:

```bash
flutter build ipa --flavor paid -t lib/main_paid.dart --release
```

---

# 22. Product Roadmap

## Version 1

```txt
Scientific calculator
2D graphing
Calculation history
Settings
Unit converter
Free/paid flavors
Ads in free version only
No backend
```

## Version 2

```txt
Equation solver
Matrix calculator
Constants library
Fractions
Complex numbers
More graph functions
Export history
```

## Version 3

```txt
Derivatives
Integrals
Statistics
Regression
3D graphing
Custom math parser
```

---

# 23. Final Instruction for Codex

```txt
Build this app step by step. After each step:
1. Run flutter analyze.
2. Run relevant tests.
3. Fix errors before moving to the next step.
4. Keep the app fully offline.
5. Keep free and paid logic controlled through AppConfig and flavors.
6. Do not mention or reference any competitor app names anywhere in the project.
```
