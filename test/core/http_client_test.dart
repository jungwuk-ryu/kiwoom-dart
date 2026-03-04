import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kiwoom_open_api_rest/kiwoom_open_api_rest.dart';
import 'package:test/test.dart';

import '../support/fake_token_provider.dart';

void main() {
  group('KiwoomHttpClient retry-after parsing', () {
    test('uses delay-seconds retry-after value', () async {
      final mock = MockClient(
        (request) async => http.Response(
          jsonEncode(<String, dynamic>{'return_code': 429}),
          429,
          headers: const <String, String>{'retry-after': '3'},
        ),
      );
      final client = _newClient(mock);

      await expectLater(
        () => client.invokeRaw(
          KiwoomEndpoints.getStockInfo,
          <String, dynamic>{'stkCd': '005930'},
        ),
        throwsA(
          isA<KiwoomRateLimitError>().having(
            (error) => error.retryAfter,
            'retryAfter',
            const Duration(seconds: 3),
          ),
        ),
      );
    });

    test('parses IMF-fixdate retry-after into duration', () async {
      final retryAt = DateTime.now().toUtc().add(const Duration(seconds: 3));
      final mock = MockClient(
        (request) async => http.Response(
          jsonEncode(<String, dynamic>{'return_code': 429}),
          429,
          headers: <String, String>{'retry-after': _formatImfFixdate(retryAt)},
        ),
      );
      final client = _newClient(mock);

      await expectLater(
        () => client.invokeRaw(
          KiwoomEndpoints.getStockInfo,
          <String, dynamic>{'stkCd': '005930'},
        ),
        throwsA(
          isA<KiwoomRateLimitError>().having(
            (error) => error.retryAfter,
            'retryAfter',
            predicate<Duration?>(
              (duration) =>
                  duration != null &&
                  duration >= Duration.zero &&
                  duration <= const Duration(seconds: 4),
              'duration between zero and four seconds',
            ),
          ),
        ),
      );
    });

    test('parses rfc850 retry-after into duration', () async {
      final retryAt = DateTime.now().toUtc().add(const Duration(seconds: 3));
      final mock = MockClient(
        (request) async => http.Response(
          jsonEncode(<String, dynamic>{'return_code': 429}),
          429,
          headers: <String, String>{'retry-after': _formatRfc850Date(retryAt)},
        ),
      );
      final client = _newClient(mock);

      await expectLater(
        () => client.invokeRaw(
          KiwoomEndpoints.getStockInfo,
          <String, dynamic>{'stkCd': '005930'},
        ),
        throwsA(
          isA<KiwoomRateLimitError>().having(
            (error) => error.retryAfter,
            'retryAfter',
            predicate<Duration?>(
              (duration) =>
                  duration != null &&
                  duration >= Duration.zero &&
                  duration <= const Duration(seconds: 4),
              'duration between zero and four seconds',
            ),
          ),
        ),
      );
    });

    test('parses asctime retry-after into duration', () async {
      final retryAt = DateTime.now().toUtc().add(const Duration(seconds: 3));
      final mock = MockClient(
        (request) async => http.Response(
          jsonEncode(<String, dynamic>{'return_code': 429}),
          429,
          headers: <String, String>{'retry-after': _formatAsctimeDate(retryAt)},
        ),
      );
      final client = _newClient(mock);

      await expectLater(
        () => client.invokeRaw(
          KiwoomEndpoints.getStockInfo,
          <String, dynamic>{'stkCd': '005930'},
        ),
        throwsA(
          isA<KiwoomRateLimitError>().having(
            (error) => error.retryAfter,
            'retryAfter',
            predicate<Duration?>(
              (duration) =>
                  duration != null &&
                  duration >= Duration.zero &&
                  duration <= const Duration(seconds: 4),
              'duration between zero and four seconds',
            ),
          ),
        ),
      );
    });

    test('normalizes past IMF-fixdate retry-after to zero', () async {
      final retryAt =
          DateTime.now().toUtc().subtract(const Duration(seconds: 2));
      final mock = MockClient(
        (request) async => http.Response(
          jsonEncode(<String, dynamic>{'return_code': 429}),
          429,
          headers: <String, String>{'retry-after': _formatImfFixdate(retryAt)},
        ),
      );
      final client = _newClient(mock);

      await expectLater(
        () => client.invokeRaw(
          KiwoomEndpoints.getStockInfo,
          <String, dynamic>{'stkCd': '005930'},
        ),
        throwsA(
          isA<KiwoomRateLimitError>().having(
            (error) => error.retryAfter,
            'retryAfter',
            Duration.zero,
          ),
        ),
      );
    });

    test('returns null retry-after for invalid values', () async {
      final mock = MockClient(
        (request) async => http.Response(
          jsonEncode(<String, dynamic>{'return_code': 429}),
          429,
          headers: const <String, String>{'retry-after': 'invalid'},
        ),
      );
      final client = _newClient(mock);

      await expectLater(
        () => client.invokeRaw(
          KiwoomEndpoints.getStockInfo,
          <String, dynamic>{'stkCd': '005930'},
        ),
        throwsA(
          isA<KiwoomRateLimitError>().having(
            (error) => error.retryAfter,
            'retryAfter',
            isNull,
          ),
        ),
      );
    });

    test('returns null retry-after for negative delay-seconds', () async {
      final mock = MockClient(
        (request) async => http.Response(
          jsonEncode(<String, dynamic>{'return_code': 429}),
          429,
          headers: const <String, String>{'retry-after': '-1'},
        ),
      );
      final client = _newClient(mock);

      await expectLater(
        () => client.invokeRaw(
          KiwoomEndpoints.getStockInfo,
          <String, dynamic>{'stkCd': '005930'},
        ),
        throwsA(
          isA<KiwoomRateLimitError>().having(
            (error) => error.retryAfter,
            'retryAfter',
            isNull,
          ),
        ),
      );
    });
  });
}

KiwoomClient _newClient(http.Client httpClient) {
  return KiwoomClient.withTokenProvider(
    tokenProvider: FakeTokenProvider('token'),
    options: const KiwoomClientOptions(
      env: KiwoomEnv.mock,
      retryPolicy: RetryPolicy(
        maxRetries: 0,
        baseDelay: Duration.zero,
        maxDelay: Duration.zero,
        jitterRatio: 0,
      ),
    ),
    httpClient: httpClient,
  );
}

String _formatImfFixdate(DateTime value) {
  const weekDays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final utc = value.toUtc();
  final weekDay = weekDays[utc.weekday - 1];
  final month = months[utc.month - 1];
  final day = utc.day.toString().padLeft(2, '0');
  final hour = utc.hour.toString().padLeft(2, '0');
  final minute = utc.minute.toString().padLeft(2, '0');
  final second = utc.second.toString().padLeft(2, '0');
  return '$weekDay, $day $month ${utc.year} $hour:$minute:$second GMT';
}

String _formatRfc850Date(DateTime value) {
  const fullWeekDays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final utc = value.toUtc();
  final weekDay = fullWeekDays[utc.weekday - 1];
  final month = months[utc.month - 1];
  final day = utc.day.toString().padLeft(2, '0');
  final year = (utc.year % 100).toString().padLeft(2, '0');
  final hour = utc.hour.toString().padLeft(2, '0');
  final minute = utc.minute.toString().padLeft(2, '0');
  final second = utc.second.toString().padLeft(2, '0');
  return '$weekDay, $day-$month-$year $hour:$minute:$second GMT';
}

String _formatAsctimeDate(DateTime value) {
  const weekDays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final utc = value.toUtc();
  final weekDay = weekDays[utc.weekday - 1];
  final month = months[utc.month - 1];
  final day = utc.day.toString().padLeft(2, ' ');
  final hour = utc.hour.toString().padLeft(2, '0');
  final minute = utc.minute.toString().padLeft(2, '0');
  final second = utc.second.toString().padLeft(2, '0');
  return '$weekDay $month $day $hour:$minute:$second ${utc.year}';
}
