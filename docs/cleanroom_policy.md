# Cleanroom Policy

## Goal

This project is implemented as a cleanroom wrapper.

- Source of truth: Kiwoom official API documentation only.
- Third-party wrappers are not used as implementation source.

## Rules

1. Do not copy code from external wrappers.
2. Every endpoint metadata entry must include official provenance.
3. `api-id`, path, and request mappings must be validated by contract tests.
4. Metadata drift must be detected by manifest signature checks.

## Verification

Run:

```bash
dart run tool/verify_official_metadata.dart
dart analyze
dart test
```
