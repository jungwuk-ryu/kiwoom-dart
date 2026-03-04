import 'dart:async';

import 'package:kiwoom_dart/src/auth/kiwoom_auth.dart';

/// 인증 토큰 제공 인터페이스입니다.
abstract interface class TokenProvider {
  /// 사용 가능한 액세스 토큰을 반환합니다.
  Future<String> getToken();

  /// 캐시된 토큰 상태를 무효화합니다.
  Future<void> invalidate();
}

/// 고정 문자열 토큰을 반환하는 [TokenProvider] 구현입니다.
class StaticTokenProvider implements TokenProvider {
  StaticTokenProvider(String token) : _token = token;

  String _token;

  @override

  /// 현재 저장된 토큰을 반환합니다.
  ///
  /// 토큰이 비어 있으면 `StateError`를 발생시킵니다.
  Future<String> getToken() async {
    if (_token.isEmpty) {
      throw StateError('Static token is empty');
    }
    return _token;
  }

  @override

  /// 현재 토큰을 빈 문자열로 초기화합니다.
  Future<void> invalidate() async {
    _token = '';
  }

  /// 내부 토큰 값을 갱신합니다.
  void update(String token) {
    _token = token;
  }
}

/// [KiwoomAuth]를 이용해 토큰을 자동 발급/갱신하는 [TokenProvider] 구현입니다.
class AutoRefreshTokenProvider implements TokenProvider {
  AutoRefreshTokenProvider({
    required KiwoomAuth auth,
    this.refreshBefore = const Duration(seconds: 60),
  }) : _auth = auth;

  final KiwoomAuth _auth;
  final Duration refreshBefore;

  KiwoomToken? _cached;
  Future<void>? _inFlightRefresh;

  @override

  /// 캐시 토큰이 없거나 만료 임박(`refreshBefore`)이면 재발급 후 반환합니다.
  Future<String> getToken() async {
    if (_cached == null || _isExpiringSoon(_cached!)) {
      await _refreshToken();
    }
    return _cached!.token;
  }

  /// 캐시 상태와 무관하게 토큰을 즉시 재발급합니다.
  Future<void> forceRefresh() => _refreshToken(force: true);

  @override

  /// 캐시된 토큰을 제거합니다.
  Future<void> invalidate() async {
    _cached = null;
  }

  bool _isExpiringSoon(KiwoomToken token) {
    return token.expiresAt.isBefore(DateTime.now().add(refreshBefore));
  }

  Future<void> _refreshToken({bool force = false}) async {
    if (!force && _cached != null && !_isExpiringSoon(_cached!)) {
      return;
    }

    if (_inFlightRefresh != null) {
      return _inFlightRefresh!;
    }

    final completer = Completer<void>();
    _inFlightRefresh = completer.future;

    () async {
      try {
        _cached = await _auth.issueToken();
        completer.complete();
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      } finally {
        _inFlightRefresh = null;
      }
    }();

    return _inFlightRefresh!;
  }
}
