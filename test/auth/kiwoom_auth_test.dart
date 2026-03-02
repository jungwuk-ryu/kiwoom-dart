import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kiwoom_open_api_rest/kiwoom_open_api_rest.dart';
import 'package:test/test.dart';

void main() {
  group('KiwoomAuth', () {
    test('issues token and parses expiry', () async {
      final mock = MockClient((request) async {
        expect(request.url.path, '/oauth2/token');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['grant_type'], 'client_credentials');
        expect(body['appkey'], 'app');
        expect(body['secretkey'], 'secret');

        return http.Response(
          jsonEncode(<String, dynamic>{
            'token_type': 'Bearer',
            'token': 'abc123',
            'expires_dt': '20260302120000',
          }),
          200,
          headers: const <String, String>{'content-type': 'application/json'},
        );
      });

      final auth = KiwoomAuth(
        appKey: 'app',
        secretKey: 'secret',
        env: KiwoomEnv.mock,
        httpClient: mock,
      );

      final token = await auth.issueToken();
      expect(token.token, 'abc123');
      expect(token.tokenType, 'Bearer');
      expect(token.expiresAt.year, 2026);
      expect(token.expiresAt.month, 3);
      expect(token.expiresAt.day, 2);
    });

    test('maps 401 to authentication error', () async {
      final mock = MockClient((request) async {
        return http.Response('{"message":"unauthorized"}', 401);
      });

      final auth = KiwoomAuth(
        appKey: 'app',
        secretKey: 'secret',
        env: KiwoomEnv.mock,
        httpClient: mock,
      );

      await expectLater(
        auth.issueToken(),
        throwsA(isA<KiwoomAuthenticationError>()),
      );
    });

    test('revokes token successfully', () async {
      final mock = MockClient((request) async {
        expect(request.url.path, '/oauth2/revoke');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['token'], 'abc123');

        return http.Response('{}', 200);
      });

      final auth = KiwoomAuth(
        appKey: 'app',
        secretKey: 'secret',
        env: KiwoomEnv.mock,
        httpClient: mock,
      );

      await auth.revokeToken('abc123');
    });
  });
}
