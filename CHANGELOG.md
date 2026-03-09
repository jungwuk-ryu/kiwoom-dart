# Changelog

## 0.2.0

- Add the first production-ready WebSocket foundation with `LOGIN`, `PING`, `REG`, `REMOVE`, `REAL`, and condition-search support.
- Expose realtime frames and events through `KiwoomClient.realtime`, backed by mock-server coverage for connect, subscribe, condition search, and lifecycle flows.
- Update package metadata, docs, example guidance, and production checklist for the `0.2.x` release line.

## 0.1.0

- Promote the REST core from development preview to the first stable `0.1.x` release.
- Keep the public REST surface, metadata verification, retry/rate-limit handling, and order-safety guards aligned with the verified test suite.

## 0.1.0-dev.2

- Breaking: package name renamed from `kiwoom_open_api_rest` to `kiwoom_dart`.
- Breaking: public entrypoint renamed from `lib/kiwoom_open_api_rest.dart` to `lib/kiwoom_dart.dart`.
- Updated package metadata URLs to `https://github.com/jungwuk-ryu/kiwoom-dart`.
- Renamed `docs/` directory to `doc/` for pub package layout convention.
- Updated all internal/example/test/tool imports to `package:kiwoom_dart/...`.
- Updated example and quick start snippets to read credentials from environment
  variables (`KIWOOM_APP_KEY`, `KIWOOM_SECRET_KEY`).

Migration:
- Replace `import 'package:kiwoom_open_api_rest/kiwoom_open_api_rest.dart';`
  with `import 'package:kiwoom_dart/kiwoom_dart.dart';`.

## 0.1.0-dev.1

- Initial implementation skeleton.
- Added official-doc provenance fields to endpoint metadata.
- Added metadata manifest/signature verification.
- Added cleanroom policy documentation and CI verification step.
