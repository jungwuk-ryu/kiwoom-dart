import 'package:kiwoom_open_api_rest/src/core/errors.dart';

class TokenBucketRateLimiter {
  TokenBucketRateLimiter({
    required this.requestsPerSecond,
    required this.burst,
  }) : _tokens = burst.toDouble();

  final double requestsPerSecond;
  final int burst;

  double _tokens;
  DateTime _lastRefillAt = DateTime.now();

  Future<void> acquire({Duration timeout = const Duration(seconds: 30)}) async {
    if (requestsPerSecond <= 0) {
      return;
    }

    final deadline = DateTime.now().add(timeout);

    while (true) {
      _refillTokens();
      if (_tokens >= 1) {
        _tokens -= 1;
        return;
      }

      final waitMs =
          (((1 - _tokens) / requestsPerSecond) * 1000).ceil().clamp(1, 1000) as int;
      final wakeTime = DateTime.now().add(Duration(milliseconds: waitMs));
      if (wakeTime.isAfter(deadline)) {
        throw KiwoomRateLimitError(
          'Rate limit wait timeout exceeded',
          retryable: true,
        );
      }

      await Future<void>.delayed(Duration(milliseconds: waitMs));
    }
  }

  void _refillTokens() {
    final now = DateTime.now();
    final elapsedMicros = now.difference(_lastRefillAt).inMicroseconds;
    if (elapsedMicros <= 0) {
      return;
    }

    final refill = (elapsedMicros / 1000000) * requestsPerSecond;
    _tokens = (_tokens + refill).clamp(0, burst.toDouble());
    _lastRefillAt = now;
  }
}
