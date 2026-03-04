import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kiwoom_open_api_rest/kiwoom_open_api_rest.dart';
import 'package:test/test.dart';
import '../support/fake_token_provider.dart';

void main() {
  group('KiwoomClient.invokeRaw', () {
    test('maps api-id, body, and continuation headers', () async {
      late http.Request captured;
      final mock = MockClient((request) async {
        captured = request;
        return http.Response(
          '{"return_code":0,"data":{"ok":true}}',
          200,
          headers: const <String, String>{
            'cont-yn': 'N',
            'next-key': '',
          },
        );
      });

      final client = KiwoomClient.withTokenProvider(
        tokenProvider: FakeTokenProvider('token-1'),
        options: const KiwoomClientOptions(env: KiwoomEnv.mock),
        httpClient: mock,
      );

      final response = await client.invokeRaw(
        KiwoomEndpoints.getStockInfo,
        <String, dynamic>{'stkCd': '005930'},
      );

      expect(captured.url.path, '/api/dostk/stkinfo');
      expect(captured.headers['api-id'], 'ka10001');
      expect(captured.headers['authorization'], 'Bearer token-1');

      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['stk_cd'], '005930');

      expect(response.statusCode, 200);
      expect(response.hasContinuation, false);
      expect(response.body['return_code'], 0);
    });

    test('normalizes lowercase contYn before sending headers', () async {
      late http.Request captured;
      final mock = MockClient((request) async {
        captured = request;
        return http.Response('{"return_code":0}', 200);
      });

      final client = KiwoomClient.withTokenProvider(
        tokenProvider: FakeTokenProvider('token-1'),
        options: const KiwoomClientOptions(env: KiwoomEnv.mock),
        httpClient: mock,
      );

      await client.invokeRaw(
        KiwoomEndpoints.getStockInfo,
        <String, dynamic>{'stkCd': '005930'},
        contYn: 'y',
        nextKey: 'NEXT',
      );

      expect(captured.headers['cont-yn'], 'Y');
      expect(captured.headers['next-key'], 'NEXT');
    });

    test('throws when contYn is not Y or N', () async {
      var called = false;
      final mock = MockClient((request) async {
        called = true;
        return http.Response('{"return_code":0}', 200);
      });

      final client = KiwoomClient.withTokenProvider(
        tokenProvider: FakeTokenProvider('token-1'),
        options: const KiwoomClientOptions(env: KiwoomEnv.mock),
        httpClient: mock,
      );

      await expectLater(
        () => client.invokeRaw(
          KiwoomEndpoints.getStockInfo,
          <String, dynamic>{'stkCd': '005930'},
          contYn: 'invalid',
        ),
        throwsA(isA<KiwoomValidationError>()),
      );

      expect(called, false);
    });
  });
}
