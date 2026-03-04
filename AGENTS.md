# Repository Guidelines

## Project Structure & Module Organization
- `lib/kiwoom_open_api_rest.dart` is the public export surface.
- `lib/src/core/` contains transport, retry, rate limiting, errors, and shared types.
- `lib/src/auth/` contains OAuth and token-provider logic.
- `lib/src/kiwoom/domains/` holds typed domain APIs (`market`, `order`, `account`, `chart`, `stock_info`).
- `lib/src/kiwoom/metadata/` stores endpoint definitions and the signed metadata manifest.
- `test/` mirrors runtime modules (`test/core`, `test/auth`, `test/kiwoom`).
- `tool/verify_official_metadata.dart` validates metadata integrity and provenance.
- `docs/` contains cleanroom and production guidance; `example/main.dart` is a runnable usage sample.

## Build, Test, and Development Commands
- `dart pub get` - install dependencies.
- `dart analyze` - run static analysis and lints.
- `dart test` - run all tests.
- `dart test --coverage=coverage` - CI-style test run with coverage output.
- `dart run tool/verify_official_metadata.dart` - verify metadata manifest and official-doc provenance.
- `dart run tool/preflight.dart` - run metadata verify, analyze, and tests in one command.
- `dart run example/main.dart` - run the local example (defaults to mock environment).

## Coding Style & Naming Conventions
- Follow standard Dart formatting (`dart format .`), 2-space indentation, and trailing commas in multiline literals.
- Lint baseline is `package:lints/recommended.yaml` plus enforced rules like `avoid_print` and `prefer_single_quotes`.
- Use `snake_case.dart` file names, `PascalCase` for types, and `camelCase` for members.
- Prefer typed domain methods; use `invokeRaw` only for endpoints not yet wrapped.

## Testing Guidelines
- Testing uses `package:test`.
- Name test files `*_test.dart` and place them in the matching module folder (for example, `test/kiwoom/order_safety_test.dart`).
- Update contract tests when metadata, API IDs, mappings, or manifest logic changes.
- No explicit minimum coverage threshold is defined; maintain or improve coverage in touched areas.

## Commit & Pull Request Guidelines
- Use Conventional Commits (as in history): `feat(scope): ...`, `fix(scope): ...`, `test(scope): ...`, `docs: ...`, `chore: ...`.
- Keep commits focused and scoped (for example, `core`, `auth`, `kiwoom`, `metadata`).
- For PRs, include: change summary, linked issue (if available), and validation output for `dart run tool/verify_official_metadata.dart`, `dart analyze`, and `dart test`.
- Update `CHANGELOG.md` for user-facing changes.

## Security & Configuration Tips
- Never commit API credentials; use a secure secret manager.
- Examples use `KiwoomEnv.mock`; before production, switch to `prod` and review order-safety and retry/rate-limit settings per `docs/production_checklist.md`.
