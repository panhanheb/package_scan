# Contributing

## Workflow

1. Check `AGENTS.md` and open an issue for broad API changes.
2. Keep engine-specific objects inside an adapter and expose normalized package models.
3. Add or update unit/widget tests for public behavior and a matching example when changing customization.
4. Update platform limitations and API documentation when behavior changes.
5. Run formatting, analysis, both test suites, the example web build, and the publishing dry run.
6. For a release, follow [the publishing workflow](PUBLISHING.md).

## Code expectations

- Follow Effective Dart and sound null safety.
- Avoid state-management dependencies and app-specific behavior.
- Use the localization model/builders for default user-facing text.
- Do not log, upload, persist, or automatically navigate to scanned values.
- Keep public exports intentional in `lib/mobileapp_scanner.dart`.
- Document platform-specific engine limitations rather than implying unsupported behavior.

Do not publish to pub.dev or create a production release without explicit approval.
