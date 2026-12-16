# Repository guidance

This repository contains the `mobileapp_scanner` Flutter package and its example app.

## Development

- Keep the package framework-neutral: do not introduce Provider, Riverpod, BLoC, or application-specific services.
- Keep the scanning engine behind `ScannerEngine`; map engine data into public package models.
- Keep user-facing scanner text in `ScannerLocalization` or consumer builders.
- Do not log, persist, upload, or automatically open scanned values.
- Treat camera ownership and stream subscriptions explicitly. An externally supplied controller is owned by the caller.
- Update the example and docs when a public API or platform behavior changes.

## Checks

Run `dart format lib test example/lib example/test`, `flutter analyze`, `flutter test`, then analyze and test from `example/`. Run `flutter build web --release` and `dart pub publish --dry-run` for release preparation. Camera behavior still requires physical-device checks listed in `docs/TESTING.md`.

Do not publish a package or create a release from this repository without explicit approval.

