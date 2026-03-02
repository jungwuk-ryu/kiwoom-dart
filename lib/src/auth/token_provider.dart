import 'dart:async';

import 'package:kiwoom_open_api_rest/src/auth/kiwoom_auth.dart';

abstract interface class TokenProvider {
  Future<String> getToken();

  Future<void> invalidate();
}

class StaticTokenProvider implements TokenProvider {
  StaticTokenProvider(String token) : _token = token;

  String _token;

  @override
  Future<String> getToken() async {
    if (_token.isEmpty) {
      throw StateError('Static token is empty');
    }
    return _token;
  }

  @override
  Future<void> invalidate() async {
    _token = '';
  }

  void update(String token) {
    _token = token;
  }
}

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
  Future<String> getToken() async {
    if (_cached == null || _isExpiringSoon(_cached!)) {
      await _refreshToken();
    }
    return _cached!.token;
  }

  Future<void> forceRefresh() => _refreshToken(force: true);

  @override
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
