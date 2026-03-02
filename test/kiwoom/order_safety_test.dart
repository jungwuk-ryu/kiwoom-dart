import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kiwoom_open_api_rest/kiwoom_open_api_rest.dart';
import 'package:test/test.dart';

class _FakeTokenProvider implements TokenProvider {
  _FakeTokenProvider(this.token);

  String token;

  @override
  Future<String> getToken() async => token;

  @override
  Future<void> invalidate() async {
    token = '';
  }
}

void main() {
  group('OrderDomain safety', () {
    test('dryRun does not call remote endpoint', () async {
      var called = false;
      final mock = MockClient((request) async {
        called = true;
        return http.Response('{}', 500);
      });

      final client = KiwoomClient.withTokenProvider(
        tokenProvider: _FakeTokenProvider('token'),
        options: const KiwoomClientOptions(
          env: KiwoomEnv.mock,
          orderSafety: OrderSafetyOptions(maxOrderQuantity: 1000),
        ),
        httpClient: mock,
      );

      final response = await client.order.buy(
        dmstStexTp: 'KRX',
        stkCd: '005930',
        ordQty: 10,
        trdeTp: '00',
        idempotencyKey: 'dry-run-key',
        dryRun: true,
      );

      expect(called, false);
      expect(response.body['dryRun'], true);
      expect(response.body['apiId'], 'kt10000');
    });

    test('throws when duplicate idempotency key is used', () async {
      final mock = MockClient((request) async {
        return http.Response('{"return_code":0}', 200);
      });

      final client = KiwoomClient.withTokenProvider(
        tokenProvider: _FakeTokenProvider('token'),
        options: const KiwoomClientOptions(env: KiwoomEnv.mock),
        httpClient: mock,
      );

      await client.order.buy(
        dmstStexTp: 'KRX',
        stkCd: '005930',
        ordQty: 1,
        trdeTp: '00',
        idempotencyKey: 'dup-key',
      );

      await expectLater(
        client.order.buy(
          dmstStexTp: 'KRX',
          stkCd: '005930',
          ordQty: 1,
          trdeTp: '00',
          idempotencyKey: 'dup-key',
        ),
        throwsA(isA<KiwoomValidationError>()),
      );
    });

    test('enforces max order amount', () async {
      final mock = MockClient((request) async => http.Response('{}', 200));

      final client = KiwoomClient.withTokenProvider(
        tokenProvider: _FakeTokenProvider('token'),
        options: const KiwoomClientOptions(
          env: KiwoomEnv.mock,
          orderSafety: OrderSafetyOptions(maxOrderAmount: 1000),
        ),
        httpClient: mock,
      );

      await expectLater(
        client.order.buy(
          dmstStexTp: 'KRX',
          stkCd: '005930',
          ordQty: 10,
          trdeTp: '00',
          ordUv: '200',
        ),
        throwsA(isA<KiwoomValidationError>()),
      );
    });
  });
}
