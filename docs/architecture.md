# Architecture

Project architecture notes will be added here as the scientific calculator application is implemented.

Use this file for durable human-readable module boundaries, data flow, and important design constraints.

## Feature Gates

- Free and paid behavior is configured through `AppConfig`.
- `FeatureGate` derives runtime access, ad visibility, and configurable limits from `AppConfig`.
- Free defaults keep core calculator features available, enable ads, save up to 3 graph expressions, retain the latest 100 history items, and reserve future advanced matrix tools.
- Paid defaults disable ads and remove current feature limits.

## Calculator Input Model

- `CalculatorController` owns expression input, RPN stack input, live preview, answer recall, memory register, and shift-state behavior.
- `CalculatorState` is intentionally session-scoped for calculator interaction state. Durable user preferences stay in `AppSettings`.
- `SHIFT` is a momentary modifier: the next supported key uses its overline action and then clears shift state.
- Memory is session-scoped and real-number only for now. Complex calculation support remains available, but memory store/add/subtract rejects complex formatted values to avoid ambiguous recall syntax.
- Fraction, DMS, percent, factorial, and random helpers are controller-level utilities because they operate on the current evaluated real value rather than on parser-native expression syntax.
- Output formatting uses `AppSettings.decimalPrecision`, `scientificNotation`, and `thousandsSeparators`.

## Feature Inventory

- The canonical human-readable feature list is `docs/features.md`.
