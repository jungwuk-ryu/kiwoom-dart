# kiwoom_dart

[English](README.md) | [한국어](README.ko.md)

키움 Open API REST 및 WebSocket용 Dart/Flutter 래퍼입니다.

## 릴리즈 안내

- `0.1.x`는 안정화된 REST 코어 릴리즈 라인입니다.
- 실전 사용 전에는 주문 안전 설정과 환경 구성을 모의투자/안전한 환경에서 검증하세요.

## 주요 기능

- OAuth 토큰 발급/폐기 및 자동 갱신
- 국내 주식 핵심 엔드포인트용 도메인 기반 타입 메서드
- 미지원 엔드포인트를 위한 `invokeRaw` 호출
- 연속 조회 보조 (`cont-yn` / `next-key`)
- 재시도 및 속도 제한 처리
- WebSocket 실시간 연결/로그인, 구독/해지, 조건검색 지원
- 주문 안전 가드 (`dryRun`, 멱등성 키, 금액/수량 제한)
- 엔드포인트 메타데이터별 공식 문서 출처 추적
- 클린룸 추적성을 위한 메타데이터 매니페스트/서명 검증

## 빠른 시작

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

final conditions = await client.realtime.fetchConditionList();
print(conditions.map((item) => item.name).toList());
```

## 개발 검증 절차

변경사항 푸시 전에 아래 순서로 실행하세요.

```bash
dart pub get
dart run tool/verify_official_metadata.dart
dart analyze
dart test
```

원클릭 실행이 필요하면 아래 명령을 사용할 수 있습니다.

```bash
dart run tool/preflight.dart
```

## 상태

- v0.1.x: REST 코어 릴리즈
- v0.2.x: REST + WebSocket 릴리즈 라인

## 실시간 빠른 시작

```dart
final client = KiwoomClient.withCredentials(
  appKey: appKey,
  secretKey: secretKey,
  options: const KiwoomClientOptions(env: KiwoomEnv.mock),
);

await client.realtime.connect();
await client.realtime.register(
  groupNo: '1',
  data: const <KiwoomRealtimeRegistration>[
    KiwoomRealtimeRegistration(
      items: <String>['005930'],
      types: <String>['0B'],
    ),
  ],
);

await for (final event in client.realtime.events) {
  print('event ${event.type} ${event.item} ${event.values}');
  break;
}
```

## 클린룸 소스 정책

- 명세의 단일 출처는 키움 공식 API 가이드입니다.
  - `https://openapi.kiwoom.com/m/guide/apiguide?dummyVal=0`
- 모든 엔드포인트 메타데이터에는 출처 정보(`source`, `docUrl`, `verifiedAt`)가 포함됩니다.
- 메타데이터 무결성은 아래 명령으로 검증합니다.

```bash
dart run tool/verify_official_metadata.dart
```

자세한 정책은 [`doc/cleanroom_policy.md`](doc/cleanroom_policy.md)를 참고하세요.
