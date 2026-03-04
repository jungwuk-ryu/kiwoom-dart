import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:kiwoom_dart/src/core/errors.dart';
import 'package:kiwoom_dart/src/core/types.dart';

/// 키움 OAuth 토큰 응답 모델입니다.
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

/// 키움증권 REST OAuth 클라이언트입니다.
///
/// 공식 가이드 기준 인증 엔드포인트:
/// - 토큰 발급: `POST /oauth2/token`
/// - 토큰 폐기: `POST /oauth2/revoke`
/// - 가이드: `https://openapi.kiwoom.com/m/guide/apiguide?dummyVal=0`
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

  /// 액세스 토큰을 발급합니다.
  ///
  /// 요청 본문은 공식 필드 그대로 아래 키를 사용합니다.
  /// - `grant_type`: `client_credentials`
  /// - `appkey`
  /// - `secretkey`
  ///
  /// 응답에서 `token`, `token_type`, `expires_dt`를 읽어 [KiwoomToken]을 반환합니다.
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

  /// 액세스 토큰을 폐기합니다.
  ///
  /// 요청 본문은 공식 필드 그대로 아래 키를 사용합니다.
  /// - `appkey`
  /// - `secretkey`
  /// - `token`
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

  /// 내부에서 소유한 HTTP 클라이언트를 정리합니다.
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
