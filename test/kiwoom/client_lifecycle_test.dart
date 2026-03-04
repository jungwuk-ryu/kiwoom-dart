import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kiwoom_open_api_rest/kiwoom_open_api_rest.dart';
import 'package:test/test.dart';

import '../support/fake_token_provider.dart';

void main() {
  group('KiwoomClient lifecycle', () {
    test('dispose is idempotent', () {
      final mock = MockClient(
          (request) async => http.Response('{"return_code":0}', 200));
      final client = KiwoomClient.withTokenProvider(
        tokenProvider: FakeTokenProvider('token'),
        options: const KiwoomClientOptions(env: KiwoomEnv.mock),
        httpClient: mock,
      );

      client.dispose();
      client.dispose();
    });

    test('throws StateError when requesting after dispose', () async {
      final mock = MockClient(
          (request) async => http.Response('{"return_code":0}', 200));
      final client = KiwoomClient.withTokenProvider(
        tokenProvider: FakeTokenProvider('token'),
        options: const KiwoomClientOptions(env: KiwoomEnv.mock),
        httpClient: mock,
      );

      client.dispose();

      await expectLater(
        () => client.invokeRaw(
          KiwoomEndpoints.getStockInfo,
          <String, dynamic>{'stkCd': '005930'},
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
