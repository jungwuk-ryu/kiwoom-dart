# kiwoom_dart

[English](README.md) | [한국어](README.ko.md)

Dart/Flutter wrapper for Kiwoom Open API REST.

## Important Notice

- This package has not been published to pub.dev yet.
- Real-world usage validation is not complete yet. Validate thoroughly in a safe environment before use.

## Features

- OAuth token issue/revoke and automatic refresh
- Domain-based typed methods for core domestic stock endpoints
- Raw invoke escape hatch for uncovered endpoints
- Continuation paging helper (`cont-yn` / `next-key`)
- Retry and rate-limit handling
- Order safety guards (`dryRun`, idempotency key, amount/quantity limits)
- Official-doc provenance attached to each endpoint metadata item
- Metadata manifest/signature verification for cleanroom traceability

## Quick Start

```dart
import 'dart:io';
import 'package:kiwoom_dart/kiwoom_dart.dart';

final appKey = Platform.environment['KIWOOM_APP_KEY'] ?? '';
final secretKey = Platform.environment['KIWOOM_SECRET_KEY'] ?? '';

final client = KiwoomClient.withCredentials(
  appKey: appKey,
  secretKey: secretKey,
  options: const KiwoomClientOptions(env: KiwoomEnv.mock),
);

final quote = await client.market.getStockQuote(stkCd: '005930');
print(quote.body);
```

## Development Validation

Run these commands before pushing changes:

```bash
dart pub get
dart run tool/verify_official_metadata.dart
dart analyze
dart test
```

Optional one-command runner:

```bash
dart run tool/preflight.dart
```

## Status

- v0.1.x: REST core MVP
- WebSocket realtime support is planned for v0.2.x

## Cleanroom Source Policy

- The only specification source is the Kiwoom official API guide:
  - `https://openapi.kiwoom.com/m/guide/apiguide?dummyVal=0`
- Endpoint metadata includes provenance (`source`, `docUrl`, `verifiedAt`).
- Metadata integrity is verified with:

```bash
dart run tool/verify_official_metadata.dart
```

See [`doc/cleanroom_policy.md`](doc/cleanroom_policy.md) for full policy.
