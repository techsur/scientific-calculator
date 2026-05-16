# Decisions

## 2026-05-02

- Initialized the repository with the standard AI agent graph tooling layout.
- Dependency Cruiser is installed as a local dev dependency and configured through `.dependency-cruiser.js`.
- Graphify and code-review-graph are installed through the repository Python virtual environment.
- lean-ctx is used as the shell-output and context compression layer when available.
- Built the Flutter app as a single codebase with free and paid entrypoints controlled by `AppConfig`.
- Used Hive for local history, graph expression persistence, converter favorites, and app settings boxes.
- Kept ad initialization in the free entrypoint only; paid entrypoint does not initialize Google Mobile Ads.
- Added `STARTUP.md`, `docs/build.md`, and `project.config.json` as the canonical setup/run/build command guides with explicit working directories.
- Documented APK versus AAB usage: APK for direct install/share, AAB for Google Play upload.

## 2026-05-03

- Added a configurable `FeatureGate` over `AppConfig`; free keeps core features with ad support and limits graph/history storage, while paid removes those limits and ads.

## 2026-05-07

- Kept calculator memory as session state instead of durable settings state; user preferences remain in `AppSettings`.
- Implemented percent, factorial, fraction, DMS, answer recall, random, and memory helpers in `CalculatorController` because these operate on the current evaluated value rather than requiring parser syntax support.
