import 'dart:convert';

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
        tokenProvider: _FakeTokenProvider('token-1'),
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
  });
}
