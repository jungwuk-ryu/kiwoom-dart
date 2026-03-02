import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:kiwoom_open_api_rest/src/core/errors.dart';
import 'package:kiwoom_open_api_rest/src/core/types.dart';

class KiwoomToken {
  const KiwoomToken({
    required this.tokenType,
    required this.token,
    required this.expiresAt,
    required this.raw,
  });

  final String tokenType;
  final String token;
  final DateTime expiresAt;
  final JsonMap raw;
}

class KiwoomAuth {
  KiwoomAuth({
    required this.appKey,
    required this.secretKey,
    required this.env,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 30),
  })  : _httpClient = httpClient ?? http.Client(),
        _ownsClient = httpClient == null;

  final String appKey;
  final String secretKey;
  final KiwoomEnv env;
  final Duration timeout;

  final http.Client _httpClient;
  final bool _ownsClient;

  Uri get _baseUri => env.baseUri;

  Future<KiwoomToken> issueToken() async {
    final uri = _baseUri.resolve('/oauth2/token');
    final requestBody = <String, dynamic>{
      'grant_type': 'client_credentials',
      'appkey': appKey,
      'secretkey': secretKey,
    };

    late http.Response response;
    try {
      response = await _httpClient
          .post(
            uri,
            headers: const <String, String>{
              'content-type': 'application/json;charset=UTF-8',
              'accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(timeout);
    } on TimeoutException catch (error) {
      throw KiwoomTimeoutError('Token request timeout', cause: error);
    } on SocketException catch (error) {
      throw KiwoomNetworkError('Token request failed', cause: error);
    }

    final body = _parseBody(response.body);
    _throwIfError(response.statusCode, body);

    final token = body['token']?.toString();
    if (token == null || token.isEmpty) {
      throw KiwoomAuthenticationError(
        'Token response did not include token field',
        statusCode: response.statusCode,
        responseBody: body,
      );
    }

    final tokenType = body['token_type']?.toString() ?? 'Bearer';
    final expiresAt = _parseExpiresAt(body['expires_dt']);

    return KiwoomToken(
      tokenType: tokenType,
      token: token,
      expiresAt: expiresAt,
      raw: body,
    );
  }

  Future<void> revokeToken(String token) async {
    final uri = _baseUri.resolve('/oauth2/revoke');
    final requestBody = <String, dynamic>{
      'appkey': appKey,
      'secretkey': secretKey,
      'token': token,
    };

    late http.Response response;
    try {
      response = await _httpClient
          .post(
            uri,
            headers: const <String, String>{
              'content-type': 'application/json;charset=UTF-8',
              'accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(timeout);
    } on TimeoutException catch (error) {
      throw KiwoomTimeoutError('Token revoke request timeout', cause: error);
    } on SocketException catch (error) {
      throw KiwoomNetworkError('Token revoke request failed', cause: error);
    }

    final body = _parseBody(response.body);
    _throwIfError(response.statusCode, body);
  }

  void dispose() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }

  void _throwIfError(int statusCode, JsonMap body) {
    if (statusCode >= 200 && statusCode < 300) {
      return;
    }

    if (statusCode == 400) {
      throw KiwoomValidationError(
        'Invalid auth request',
        statusCode: statusCode,
        responseBody: body,
      );
    }
    if (statusCode == 401) {
      throw KiwoomAuthenticationError(
        'Authentication failed',
        statusCode: statusCode,
        responseBody: body,
      );
    }
    if (statusCode == 403) {
      throw KiwoomAuthorizationError(
        'Authorization failed',
        statusCode: statusCode,
        responseBody: body,
      );
    }
    if (statusCode >= 500) {
      throw KiwoomServerError(
        'Auth server error',
        statusCode: statusCode,
        responseBody: body,
      );
    }

    throw KiwoomApiError(
      'Unexpected auth response status: $statusCode',
      statusCode: statusCode,
      responseBody: body,
    );
  }

  JsonMap _parseBody(String raw) {
    if (raw.trim().isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final decoded = jsonDecode(raw);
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
      return <String, dynamic>{'raw': raw};
    }
  }

  DateTime _parseExpiresAt(Object? rawValue) {
    final now = DateTime.now();
    if (rawValue == null) {
      return now.add(const Duration(hours: 23));
    }

    final raw = rawValue.toString().trim();
    if (raw.isEmpty) {
      return now.add(const Duration(hours: 23));
    }

    final direct = DateTime.tryParse(raw);
    if (direct != null) {
      return direct;
    }

    if (raw.length == 14 && int.tryParse(raw) != null) {
      final year = int.parse(raw.substring(0, 4));
      final month = int.parse(raw.substring(4, 6));
      final day = int.parse(raw.substring(6, 8));
      final hour = int.parse(raw.substring(8, 10));
      final minute = int.parse(raw.substring(10, 12));
      final second = int.parse(raw.substring(12, 14));
      return DateTime(year, month, day, hour, minute, second);
    }

    if (raw.length == 8 && int.tryParse(raw) != null) {
      final year = int.parse(raw.substring(0, 4));
      final month = int.parse(raw.substring(4, 6));
      final day = int.parse(raw.substring(6, 8));
      return DateTime(year, month, day, 23, 59, 59);
    }

    return now.add(const Duration(hours: 23));
  }
}
