import 'dart:io';

import 'package:kiwoom_dart/kiwoom_dart.dart';

Future<void> main() async {
  final appKey = Platform.environment['KIWOOM_APP_KEY'] ?? '';
  final secretKey = Platform.environment['KIWOOM_SECRET_KEY'] ?? '';

  if (appKey.isEmpty || secretKey.isEmpty) {
    // ignore: avoid_print
    print(
      'Set KIWOOM_APP_KEY and KIWOOM_SECRET_KEY to run the live example.',
    );
    return;
  }

  final client = KiwoomClient.withCredentials(
    appKey: appKey,
    secretKey: secretKey,
    options: const KiwoomClientOptions(
      env: KiwoomEnv.mock,
      debug: true,
    ),
  );

  try {
    final quote = await client.market.getStockQuote(stkCd: '005930');
    // ignore: avoid_print
    print(quote.body);

    final conditions = await client.realtime.fetchConditionList();
    // ignore: avoid_print
    print('condition_count=${conditions.length}');

    await for (final page in client.autoPager(
      endpoint: KiwoomEndpoints.getStockInfo,
      input: <String, dynamic>{'stkCd': '005930'},
      maxPages: 3,
    )) {
      // ignore: avoid_print
      print(
          'page hasContinuation=${page.hasContinuation} nextKey=${page.nextKey}');
    }

    if ((Platform.environment['KIWOOM_ENABLE_REALTIME'] ?? 'false') == 'true') {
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

      final event = await client.realtime.events.first.timeout(
        const Duration(seconds: 5),
      );
      // ignore: avoid_print
      print('realtime ${event.type} ${event.item} ${event.values}');
    }
  } finally {
    client.dispose();
  }
}
