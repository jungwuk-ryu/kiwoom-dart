import 'package:kiwoom_open_api_rest/kiwoom_open_api_rest.dart';
import 'package:kiwoom_open_api_rest/src/core/retry.dart';
import 'package:test/test.dart';

void main() {
  group('withRetry', () {
    test('retries on retryable error and eventually succeeds', () async {
      var attempts = 0;

      final result = await withRetry<int>(
        action: () async {
          attempts += 1;
          if (attempts < 3) {
            throw KiwoomServerError('temporary error');
          }
          return 42;
        },
        policy: const RetryPolicy(
          maxRetries: 3,
          baseDelay: Duration(milliseconds: 1),
          maxDelay: Duration(milliseconds: 2),
          jitterRatio: 0,
        ),
        shouldRetry: (error) => error is KiwoomServerError,
      );

      expect(result, 42);
      expect(attempts, 3);
    });

    test('does not retry when classifier returns false', () async {
      var attempts = 0;

      await expectLater(
        () => withRetry<void>(
          action: () async {
            attempts += 1;
            throw KiwoomValidationError('bad request');
          },
          policy: const RetryPolicy(
            maxRetries: 3,
            baseDelay: Duration(milliseconds: 1),
            maxDelay: Duration(milliseconds: 2),
            jitterRatio: 0,
          ),
          shouldRetry: (error) => error is KiwoomServerError,
        ),
        throwsA(isA<KiwoomValidationError>()),
      );

      expect(attempts, 1);
    });
  });
}
