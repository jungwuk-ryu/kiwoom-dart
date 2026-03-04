import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kiwoom_open_api_rest/src/core/errors.dart';
import 'package:kiwoom_open_api_rest/src/core/rate_limiter.dart';
import 'package:kiwoom_open_api_rest/src/core/retry.dart';
import 'package:kiwoom_open_api_rest/src/core/types.dart';

class KiwoomHttpClient {
  KiwoomHttpClient({
    required Uri baseUri,
    required Future<String> Function() tokenProvider,
    required Duration timeout,
    required RetryPolicy retryPolicy,
    required RateLimitOptions rateLimit,
    http.Client? httpClient,
    bool debug = false,
  })  : _baseUri = baseUri,
        _tokenProvider = tokenProvider,
        _timeout = timeout,
        _retryPolicy = retryPolicy,
        _debug = debug,
        _httpClient = httpClient ?? http.Client(),
        _ownsClient = httpClient == null,
        _rateLimiter = TokenBucketRateLimiter(
          requestsPerSecond: rateLimit.requestsPerSecond,
          burst: rateLimit.burst,
        );

  final Uri _baseUri;
  final Future<String> Function() _tokenProvider;
  final Duration _timeout;
  final RetryPolicy _retryPolicy;
  final bool _debug;
  final http.Client _httpClient;
  final bool _ownsClient;
  final TokenBucketRateLimiter _rateLimiter;

  Future<KiwoomResponse<JsonMap>> post({
    required String path,
    required String apiId,
    required JsonMap body,
    Map<String, String> headers = const <String, String>{},
  }) {
    return withRetry(
      action: () => _postOnce(
        path: path,
        apiId: apiId,
        body: body,
        headers: headers,
      ),
      policy: _retryPolicy,
      shouldRetry: (error) {
        if (error is KiwoomRateLimitError) {
          return true;
        }
        if (error is KiwoomServerError) {
          return true;
        }
        if (error is KiwoomNetworkError) {
          return true;
        }
        if (error is KiwoomTimeoutError) {
          return true;
        }
        return false;
      },
    );
  }

  Future<KiwoomResponse<JsonMap>> _postOnce({
    required String path,
    required String apiId,
    required JsonMap body,
    required Map<String, String> headers,
  }) async {
    await _rateLimiter.acquire(timeout: _timeout);

    final token = await _tokenProvider();
    final requestUri = _baseUri.resolve(path);
    final request = http.Request('POST', requestUri)
      ..headers.addAll(<String, String>{
        'content-type': 'application/json;charset=UTF-8',
        'accept': 'application/json',
        'authorization': 'Bearer $token',
        'api-id': apiId,
      })
      ..headers.addAll(headers)
      ..body = jsonEncode(body);

    if (_debug) {
      // ignore: avoid_print
      print(
          '[kiwoom][request] ${request.method} $requestUri api-id=$apiId body=${request.body}');
    }

    late http.Response response;
    try {
      final streamed = await _httpClient.send(request).timeout(_timeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException catch (error) {
      throw KiwoomTimeoutError(
        'Request timeout',
        apiId: apiId,
        retryable: true,
        cause: error,
      );
    } on Exception catch (error) {
      throw KiwoomNetworkError(
        'Network request failed',
        apiId: apiId,
        retryable: true,
        cause: error,
      );
    }

    final normalizedHeaders = _normalizeHeaders(response.headers);
    final responseBody = _parseJsonBody(response.body);

    if (_debug) {
      // ignore: avoid_print
      print(
          '[kiwoom][response] status=${response.statusCode} headers=$normalizedHeaders body=$responseBody');
    }

    _throwIfHttpError(
      apiId: apiId,
      response: response,
      headers: normalizedHeaders,
      responseBody: responseBody,
    );

    _throwIfBusinessError(
      apiId: apiId,
      statusCode: response.statusCode,
      headers: normalizedHeaders,
      responseBody: responseBody,
    );

    return KiwoomResponse<JsonMap>(
      headers: normalizedHeaders,
      body: responseBody,
      statusCode: response.statusCode,
    );
  }

  void dispose() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }

  void _throwIfHttpError({
    required String apiId,
    required http.Response response,
    required Map<String, String> headers,
    required JsonMap responseBody,
  }) {
    final status = response.statusCode;
    if (status >= 200 && status < 300) {
      return;
    }

    final requestId = headers['x-request-id'] ?? headers['request-id'];
    if (status == 400) {
      throw KiwoomValidationError(
        'Invalid request payload',
        statusCode: status,
        apiId: apiId,
        requestId: requestId,
        responseBody: responseBody,
      );
    }
    if (status == 401) {
      throw KiwoomAuthenticationError(
        'Authentication failed',
        statusCode: status,
        apiId: apiId,
        requestId: requestId,
        responseBody: responseBody,
      );
    }
    if (status == 403) {
      throw KiwoomAuthorizationError(
        'Authorization failed',
        statusCode: status,
        apiId: apiId,
        requestId: requestId,
        responseBody: responseBody,
      );
    }
    if (status == 429) {
      throw KiwoomRateLimitError(
        'Rate limit exceeded',
        statusCode: status,
        apiId: apiId,
        requestId: requestId,
        responseBody: responseBody,
        retryAfter: _parseRetryAfter(headers['retry-after']),
      );
    }
    if (status >= 500) {
      throw KiwoomServerError(
        'Kiwoom server error',
        statusCode: status,
        apiId: apiId,
        requestId: requestId,
        responseBody: responseBody,
      );
    }

    throw KiwoomApiError(
      'Unexpected response status: $status',
      statusCode: status,
      apiId: apiId,
      requestId: requestId,
      responseBody: responseBody,
    );
  }

  void _throwIfBusinessError({
    required String apiId,
    required int statusCode,
    required Map<String, String> headers,
    required JsonMap responseBody,
  }) {
    final returnCodeRaw = responseBody['return_code'];
    if (returnCodeRaw == null) {
      return;
    }

    final returnCode = _parseInt(returnCodeRaw);
    if (returnCode == null) {
      return;
    }

    if (returnCode == 0 || returnCode == 20) {
      return;
    }

    final requestId = headers['x-request-id'] ?? headers['request-id'];
    if (returnCode == 3) {
      throw KiwoomAuthenticationError(
        'Token expired',
        statusCode: statusCode,
        apiId: apiId,
        requestId: requestId,
        responseBody: responseBody,
      );
    }

    throw KiwoomApiError(
      'Kiwoom business error: return_code=$returnCode',
      statusCode: statusCode,
      apiId: apiId,
      requestId: requestId,
      responseBody: responseBody,
    );
  }

  Map<String, String> _normalizeHeaders(Map<String, String> headers) {
    return headers.map(
      (key, value) => MapEntry(key.toLowerCase(), value),
    );
  }

  JsonMap _parseJsonBody(String body) {
    if (body.trim().isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry(key.toString(), value),
        );
      }
      return <String, dynamic>{'data': decoded};
    } on FormatException {
      return <String, dynamic>{'raw': body};
    }
  }

  int? _parseInt(Object value) {
    if (value is int) {
      return value;
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }

  Duration? _parseRetryAfter(String? retryAfter) {
    if (retryAfter == null || retryAfter.isEmpty) {
      return null;
    }

    final trimmed = retryAfter.trim();
    final seconds = int.tryParse(trimmed);
    if (seconds != null) {
      if (seconds < 0) {
        return null;
      }
      return Duration(seconds: seconds);
    }

    final retryAt = _parseHttpDate(trimmed);
    if (retryAt == null) {
      return null;
    }

    final now = DateTime.now().toUtc();
    if (!retryAt.isAfter(now)) {
      return Duration.zero;
    }
    return retryAt.difference(now);
  }

  DateTime? _parseHttpDate(String value) {
    return _parseImfFixdate(value) ??
        _parseRfc850Date(value) ??
        _parseAsctimeDate(value);
  }

  DateTime? _parseImfFixdate(String value) {
    final match = RegExp(
      r'^[A-Za-z]{3}, (\d{2}) ([A-Za-z]{3}) (\d{4}) (\d{2}):(\d{2}):(\d{2}) GMT$',
    ).firstMatch(value);
    if (match == null) {
      return null;
    }

    final day = int.tryParse(match.group(1)!);
    final month = _parseMonth(match.group(2)!);
    final year = int.tryParse(match.group(3)!);
    final hour = int.tryParse(match.group(4)!);
    final minute = int.tryParse(match.group(5)!);
    final second = int.tryParse(match.group(6)!);
    if (day == null ||
        month == null ||
        year == null ||
        hour == null ||
        minute == null ||
        second == null) {
      return null;
    }

    try {
      return DateTime.utc(year, month, day, hour, minute, second);
    } on ArgumentError {
      return null;
    }
  }

  int? _parseMonth(String shortName) {
    switch (shortName) {
      case 'Jan':
        return 1;
      case 'Feb':
        return 2;
      case 'Mar':
        return 3;
      case 'Apr':
        return 4;
      case 'May':
        return 5;
      case 'Jun':
        return 6;
      case 'Jul':
        return 7;
      case 'Aug':
        return 8;
      case 'Sep':
        return 9;
      case 'Oct':
        return 10;
      case 'Nov':
        return 11;
      case 'Dec':
        return 12;
    }
    return null;
  }

  DateTime? _parseRfc850Date(String value) {
    final match = RegExp(
      r'^[A-Za-z]+, (\d{2})-([A-Za-z]{3})-(\d{2}) (\d{2}):(\d{2}):(\d{2}) GMT$',
    ).firstMatch(value);
    if (match == null) {
      return null;
    }

    final day = int.tryParse(match.group(1)!);
    final month = _parseMonth(match.group(2)!);
    final twoDigitYear = int.tryParse(match.group(3)!);
    final hour = int.tryParse(match.group(4)!);
    final minute = int.tryParse(match.group(5)!);
    final second = int.tryParse(match.group(6)!);
    if (day == null ||
        month == null ||
        twoDigitYear == null ||
        hour == null ||
        minute == null ||
        second == null) {
      return null;
    }

    final year = _resolveRfc850Year(twoDigitYear);
    try {
      return DateTime.utc(year, month, day, hour, minute, second);
    } on ArgumentError {
      return null;
    }
  }

  DateTime? _parseAsctimeDate(String value) {
    final match = RegExp(
      r'^[A-Za-z]{3} ([A-Za-z]{3})\s{1,2}(\d{1,2}) (\d{2}):(\d{2}):(\d{2}) (\d{4})$',
    ).firstMatch(value);
    if (match == null) {
      return null;
    }

    final month = _parseMonth(match.group(1)!);
    final day = int.tryParse(match.group(2)!);
    final hour = int.tryParse(match.group(3)!);
    final minute = int.tryParse(match.group(4)!);
    final second = int.tryParse(match.group(5)!);
    final year = int.tryParse(match.group(6)!);
    if (month == null ||
        day == null ||
        hour == null ||
        minute == null ||
        second == null ||
        year == null) {
      return null;
    }

    try {
      return DateTime.utc(year, month, day, hour, minute, second);
    } on ArgumentError {
      return null;
    }
  }

  int _resolveRfc850Year(int twoDigitYear) {
    final nowYear = DateTime.now().toUtc().year;
    var resolved = (nowYear ~/ 100) * 100 + twoDigitYear;
    if (resolved > nowYear + 50) {
      resolved -= 100;
    }
    return resolved;
  }
}
