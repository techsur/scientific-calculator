# Feature List

This document tracks the implemented and planned features for HiTech Scientific Calculator.

## Implemented

### App Flavors

- Free flavor: `HiTech Scientific Calculator`
- Paid flavor: `HiTech Scientific Calculator Pro`
- Free builds enable ads and storage limits through `FeatureGate`.
- Paid builds disable ads and remove current graph/history limits.

### Calculator

- Dense scientific keypad optimized for phone screens.
- Fullscreen calculator surface with the app sections available from `MENU`.
- First-run key-title style selection with Settings support.
- Classic, expression, and RPN input modes.
- Real and complex data-range modes.
- Degree/radian angle mode toggle.
- Live preview for valid expressions.
- Core arithmetic: add, subtract, multiply, divide, modulo, parentheses, powers.
- Scientific functions: `sin`, `cos`, `tan`, inverse trig through `SHIFT`, `sqrt`, cube-root shortcut, `log`, `ln`, `10^x`, `e^x`, and `abs`.
- Constants: `pi`, `e`, and `i`.
- Answer recall through `SHIFT` + `±`.
- Percent helper through `SHIFT` + `(`.
- Factorial helper through `SHIFT` + `4`.
- Decimal-to-fraction conversion through `d/c`.
- Decimal-degree to degree/minute/second conversion through `D°M′S`.
- Random value input through `SHIFT` + `.`.
- Sign toggle through `±`.
- Session memory register:
  - `x→M` stores the current real value.
  - `MR` recalls memory.
  - `SHIFT` + `MR` adds the current value to memory.
  - `SHIFT` + `x→M` subtracts the current value from memory.
- Output formatting honors decimal precision, scientific notation, and thousands-separator settings.
- Calculation history is saved when enabled.

### Graphing

- Multi-expression graph canvas.
- Pan, zoom, and reset viewport interactions.
- Free flavor limits saved graph expressions.
- Paid flavor removes the saved graph-expression limit.

### History

- Local calculation history.
- Searchable grouped history screen.
- Tap a history item to reuse its expression.
- Clear-history action in Settings.
- Free flavor trims history to the configured retention limit.

### Converter

- Offline unit converter.
- Categories and search.
- Favorite conversions.

### Settings

- Theme preference.
- Key-title style.
- Calculator input method.
- Calculator data range.
- Decimal precision.
- Scientific notation.
- Haptic feedback.
- Save-history toggle.
- Thousands-separator toggle.
- Reset settings.

### Tooling And Build

- Flutter analyze/test command set.
- Android free/paid APK and AAB build commands.
- Dependency Cruiser dependency graph scripts.
- Graphify architecture memory.
- code-review-graph local review memory.
- Graphviz rendering helper.

## Planned

- Matrix tools.
- Quick tour and help content.
- App icons and splash assets.
- Release signing configuration.
- Broader graph-expression parsing tests.
- More calculator widget interaction tests.
- Store-ready paid/free package metadata.
