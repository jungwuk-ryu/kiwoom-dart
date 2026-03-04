import 'package:kiwoom_open_api_rest/kiwoom_open_api_rest.dart';

Future<void> main() async {
  final client = KiwoomClient.withCredentials(
    appKey: 'YOUR_APP_KEY',
    secretKey: 'YOUR_SECRET_KEY',
    options: const KiwoomClientOptions(
      env: KiwoomEnv.mock,
      debug: true,
    ),
  );

  try {
    final quote = await client.market.getStockQuote(stkCd: '005930');
    // ignore: avoid_print
    print(quote.body);

    await for (final page in client.autoPager(
      endpoint: KiwoomEndpoints.getStockInfo,
      input: <String, dynamic>{'stkCd': '005930'},
      maxPages: 3,
    )) {
      // ignore: avoid_print
      print(
          'page hasContinuation=${page.hasContinuation} nextKey=${page.nextKey}');
    }
  } finally {
    client.dispose();
  }
}
