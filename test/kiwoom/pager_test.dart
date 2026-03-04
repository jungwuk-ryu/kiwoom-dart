import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kiwoom_open_api_rest/kiwoom_open_api_rest.dart';
import 'package:test/test.dart';
import '../support/fake_token_provider.dart';

void main() {
  group('KiwoomClient.autoPager', () {
    test('follows continuation headers until completion', () async {
      var calls = 0;
      final continuationHeaders = <Map<String, String>>[];

      final mock = MockClient((request) async {
        calls += 1;
        continuationHeaders.add(<String, String>{
          'cont-yn': request.headers['cont-yn'] ?? '',
          'next-key': request.headers['next-key'] ?? '',
        });

        if (calls == 1) {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'return_code': 0,
              'items': <int>[1],
            }),
            200,
            headers: const <String, String>{
              'cont-yn': 'Y',
              'next-key': 'NEXT-1',
            },
          );
        }

        return http.Response(
          jsonEncode(<String, dynamic>{
            'return_code': 0,
            'items': <int>[2],
          }),
          200,
          headers: const <String, String>{
            'cont-yn': 'N',
            'next-key': '',
          },
        );
      });

      final client = KiwoomClient.withTokenProvider(
        tokenProvider: FakeTokenProvider('token'),
        options: const KiwoomClientOptions(env: KiwoomEnv.mock),
        httpClient: mock,
      );

      final pages = await client
          .autoPager(
            endpoint: KiwoomEndpoints.getStockInfo,
            input: <String, dynamic>{'stkCd': '005930'},
            maxPages: 5,
          )
          .toList();

      expect(pages.length, 2);
      expect(calls, 2);
      expect(continuationHeaders.first['cont-yn'], 'N');
      expect(continuationHeaders.first['next-key'], '');
      expect(continuationHeaders.last['cont-yn'], 'Y');
      expect(continuationHeaders.last['next-key'], 'NEXT-1');
    });

    test('normalizes startContYn to uppercase', () async {
      late http.Request firstRequest;
      var calls = 0;
      final mock = MockClient((request) async {
        calls += 1;
        firstRequest = request;
        return http.Response(
          jsonEncode(<String, dynamic>{
            'return_code': 0,
            'items': <int>[1]
          }),
          200,
          headers: const <String, String>{'cont-yn': 'N', 'next-key': ''},
        );
      });

      final client = KiwoomClient.withTokenProvider(
        tokenProvider: FakeTokenProvider('token'),
        options: const KiwoomClientOptions(env: KiwoomEnv.mock),
        httpClient: mock,
      );

      final pages = await client
          .autoPager(
            endpoint: KiwoomEndpoints.getStockInfo,
            input: <String, dynamic>{'stkCd': '005930'},
            startContYn: 'n',
          )
          .toList();

      expect(calls, 1);
      expect(pages, hasLength(1));
      expect(firstRequest.headers['cont-yn'], 'N');
    });
  });
}
