# Session Log - 2026-05-03

## Goal

Continue Step 12 of `hitech_scientific_calculator_clean_codex_plan.md`: feature gates.

## Changes Made

- Added configurable `FeatureLimits` to `AppConfig`.
- Added `FeatureGate` provider/service for ad visibility, graph-expression limits, history retention limits, and future matrix-tool locking.
- Switched `AdGate` to depend on `FeatureGate`.
- Enforced free graph-expression saves at the configured limit with an upgrade message only when the user hits the lock.
- Trimmed saved calculation history to the configured free limit after successful calculations.
- Replaced the always-visible calculator upgrade banner with the existing ad gate.
- Wired the calculator matrix key to show a locked Pro message in free builds and a future-tool message in paid builds.
- Added feature-gate, graph-lock, and history-retention tests.

## Verification

- `dart format lib test`
- `flutter test`
- `flutter analyze`
- `npm run deps:cruise`
- `scripts/windows/graphify/graphify.ps1 update .`
- `scripts/windows/code-review-graph/code-review-graph.ps1 update --repo . --skip-flows`

## Next Safe Step

Add tests for graph expression parsing and calculator screen widget interactions.
