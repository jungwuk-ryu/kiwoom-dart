import 'dart:math';

import 'package:kiwoom_open_api_rest/src/core/types.dart';

typedef RetryClassifier = bool Function(Object error);

Future<T> withRetry<T>({
  required Future<T> Function() action,
  required RetryPolicy policy,
  required RetryClassifier shouldRetry,
}) async {
  final random = Random();
  var attempt = 0;

  while (true) {
    try {
      return await action();
    } catch (error) {
      if (attempt >= policy.maxRetries || !shouldRetry(error)) {
        rethrow;
      }

      final multiplier = 1 << attempt;
      var delay =
          Duration(milliseconds: policy.baseDelay.inMilliseconds * multiplier);
      if (delay > policy.maxDelay) {
        delay = policy.maxDelay;
      }

      if (policy.jitterRatio > 0) {
        final jitterFraction =
            (random.nextDouble() * 2 - 1) * policy.jitterRatio;
        final jitterMs = (delay.inMilliseconds * jitterFraction).round();
        delay = Duration(milliseconds: max(0, delay.inMilliseconds + jitterMs));
      }

      attempt += 1;
      if (delay > Duration.zero) {
        await Future<void>.delayed(delay);
      }
    }
  }
}
