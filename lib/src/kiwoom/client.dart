import 'package:http/http.dart' as http;
import 'package:kiwoom_dart/src/auth/kiwoom_auth.dart';
import 'package:kiwoom_dart/src/auth/token_provider.dart';
import 'package:kiwoom_dart/src/core/errors.dart';
import 'package:kiwoom_dart/src/core/http_client.dart';
import 'package:kiwoom_dart/src/core/types.dart';
import 'package:kiwoom_dart/src/kiwoom/domains/account_domain.dart';
import 'package:kiwoom_dart/src/kiwoom/domains/chart_domain.dart';
import 'package:kiwoom_dart/src/kiwoom/domains/market_domain.dart';
import 'package:kiwoom_dart/src/kiwoom/domains/order_domain.dart';
import 'package:kiwoom_dart/src/kiwoom/domains/stock_info_domain.dart';
import 'package:kiwoom_dart/src/kiwoom/realtime.dart';

/// 키움증권 REST API 클라이언트입니다.
///
/// 도메인별 래퍼(`stockInfo`, `market`, `chart`, `account`, `order`)와
/// 저수준 호출(`invokeRaw`, `invokePrepared`)을 제공합니다.
class KiwoomClient {
  KiwoomClient._({
    required TokenProvider tokenProvider,
    required KiwoomClientOptions options,
    required http.Client? httpClient,
    AutoRefreshTokenProvider? refreshableTokenProvider,
    KiwoomAuth? ownedAuth,
  })  : _options = options,
        _tokenProvider = tokenProvider,
        _refreshableTokenProvider = refreshableTokenProvider,
        _ownedAuth = ownedAuth,
        _transport = KiwoomHttpClient(
          baseUri: options.env.baseUri,
          tokenProvider: tokenProvider.getToken,
          timeout: options.timeout,
          retryPolicy: options.retryPolicy,
          rateLimit: options.rateLimit,
          httpClient: httpClient,
          debug: options.debug,
        );

  /// 앱키/시크릿키로 클라이언트를 생성합니다.
  ///
  /// 내부적으로 OAuth 토큰 발급(`POST /oauth2/token`)을 자동 갱신 방식으로 사용합니다.
  factory KiwoomClient.withCredentials({
    required String appKey,
    required String secretKey,
    KiwoomClientOptions options = const KiwoomClientOptions(),
    http.Client? httpClient,
    Duration refreshBefore = const Duration(seconds: 60),
  }) {
    final auth = KiwoomAuth(
      appKey: appKey,
      secretKey: secretKey,
      env: options.env,
      httpClient: httpClient,
      timeout: options.timeout,
    );

    final tokenProvider = AutoRefreshTokenProvider(
      auth: auth,
      refreshBefore: refreshBefore,
    );

    return KiwoomClient._(
      tokenProvider: tokenProvider,
      options: options,
      httpClient: httpClient,
      refreshableTokenProvider: tokenProvider,
      ownedAuth: auth,
    );
  }

  /// 이미 발급된 액세스 토큰으로 클라이언트를 생성합니다.
  factory KiwoomClient.withToken({
    required String token,
    KiwoomClientOptions options = const KiwoomClientOptions(),
    http.Client? httpClient,
  }) {
    return KiwoomClient._(
      tokenProvider: StaticTokenProvider(token),
      options: options,
      httpClient: httpClient,
    );
  }

  /// 사용자 정의 [TokenProvider]로 클라이언트를 생성합니다.
  factory KiwoomClient.withTokenProvider({
    required TokenProvider tokenProvider,
    KiwoomClientOptions options = const KiwoomClientOptions(),
    http.Client? httpClient,
  }) {
    return KiwoomClient._(
      tokenProvider: tokenProvider,
      options: options,
      httpClient: httpClient,
    );
  }

  final AutoRefreshTokenProvider? _refreshableTokenProvider;
  final KiwoomAuth? _ownedAuth;
  final KiwoomClientOptions _options;
  final TokenProvider _tokenProvider;
  final KiwoomHttpClient _transport;

  StockInfoDomain? _stockInfo;
  MarketDomain? _market;
  ChartDomain? _chart;
  AccountDomain? _account;
  OrderDomain? _order;
  KiwoomRealtimeClient? _realtime;

  bool _disposed = false;

  /// 주문 안전 설정입니다.
  OrderSafetyOptions get orderSafety => _options.orderSafety;

  /// 종목정보 도메인 API입니다.
  StockInfoDomain get stockInfo => _stockInfo ??= StockInfoDomain(this);

  /// 시세 도메인 API입니다.
  MarketDomain get market => _market ??= MarketDomain(this);

  /// 차트 도메인 API입니다.
  ChartDomain get chart => _chart ??= ChartDomain(this);

  /// 계좌 도메인 API입니다.
  AccountDomain get account => _account ??= AccountDomain(this);

  /// 주문 도메인 API입니다.
  OrderDomain get order => _order ??= OrderDomain(this);

  /// 실시간 WebSocket API입니다.
  KiwoomRealtimeClient get realtime {
    return _realtime ??= KiwoomRealtimeClient.internal(
      tokenProvider: _tokenProvider,
      uri: _options.realtimeUri ?? _options.env.webSocketUri,
      timeout: _options.timeout,
    );
  }

  /// [invokeRaw]와 동일한 단건 호출 별칭입니다.
  Future<KiwoomResponse<JsonMap>> requestOnce(
    KiwoomEndpointDefinition endpoint,
    JsonMap input, {
    String? contYn,
    String? nextKey,
  }) {
    return invokeRaw(
      endpoint,
      input,
      contYn: contYn,
      nextKey: nextKey,
    );
  }

  /// 엔드포인트 정의/입력으로 즉시 요청을 실행합니다.
  ///
  /// - 요청 준비: [prepareRequest]
  /// - 전송 실행: [invokePrepared]
  Future<KiwoomResponse<JsonMap>> invokeRaw(
    KiwoomEndpointDefinition endpoint,
    JsonMap input, {
    String? contYn,
    String? nextKey,
  }) async {
    final prepared = prepareRequest(
      endpoint,
      input,
      contYn: contYn,
      nextKey: nextKey,
    );
    return invokePrepared(prepared);
  }

  /// 엔드포인트 정의/입력으로 전송 가능한 요청 객체를 생성합니다.
  ///
  /// - `input` 검증
  /// - 기본값 적용
  /// - `contYn`/`nextKey` 정규화
  /// - 공식 body/header 키로 매핑
  KiwoomPreparedRequest prepareRequest(
    KiwoomEndpointDefinition endpoint,
    JsonMap input, {
    String? contYn,
    String? nextKey,
  }) {
    _assertNotDisposed();
    final resolvedInput =
        _resolveInput(endpoint, input, contYn: contYn, nextKey: nextKey);
    final body = _buildMappedPayload(endpoint.bodyMap, resolvedInput);
    final headers = _buildMappedHeaders(endpoint.headerParamMap, resolvedInput);

    return KiwoomPreparedRequest(
      endpoint: endpoint,
      resolvedInput: resolvedInput,
      body: body,
      headers: headers,
    );
  }

  /// 준비된 요청을 전송합니다.
  ///
  /// `KiwoomAuthenticationError` 발생 시 자동 갱신 토큰 프로바이더가 있으면
  /// 1회 강제 갱신 후 동일 요청을 재시도합니다.
  Future<KiwoomResponse<JsonMap>> invokePrepared(
      KiwoomPreparedRequest request) async {
    _assertNotDisposed();
    try {
      return await _transport.post(
        path: request.endpoint.path,
        apiId: request.endpoint.apiId,
        body: request.body,
        headers: request.headers,
      );
    } on KiwoomAuthenticationError {
      final refreshable = _refreshableTokenProvider;
      if (refreshable == null) {
        rethrow;
      }
      await refreshable.forceRefresh();
      return _transport.post(
        path: request.endpoint.path,
        apiId: request.endpoint.apiId,
        body: request.body,
        headers: request.headers,
      );
    }
  }

  /// 연속조회 응답(`cont-yn`/`next-key`)을 따라 페이지를 순회합니다.
  ///
  /// 중단 조건:
  /// - `hasContinuation == false`
  /// - `next-key` 없음
  /// - 동일 `next-key` 재등장
  /// - `maxPages` 도달
  Stream<KiwoomResponse<JsonMap>> autoPager({
    required KiwoomEndpointDefinition endpoint,
    required JsonMap input,
    String startContYn = 'N',
    String startNextKey = '',
    int maxPages = 20,
  }) async* {
    _assertNotDisposed();
    if (maxPages <= 0) {
      throw KiwoomValidationError('maxPages must be greater than zero');
    }

    var contYn = startContYn;
    var nextKey = startNextKey;
    var page = 0;
    final seenNextKeys = <String>{};

    while (true) {
      if (page >= maxPages) {
        break;
      }

      final response = await invokeRaw(
        endpoint,
        input,
        contYn: contYn,
        nextKey: nextKey,
      );
      page += 1;
      yield response;

      if (!response.hasContinuation) {
        break;
      }

      final upcomingNextKey = response.nextKey;
      if (upcomingNextKey.isEmpty) {
        break;
      }
      if (!seenNextKeys.add(upcomingNextKey)) {
        break;
      }

      contYn = 'Y';
      nextKey = upcomingNextKey;
    }
  }

  /// 내부 HTTP 리소스를 해제합니다.
  ///
  /// 여러 번 호출해도 안전합니다.
  void dispose() {
    if (_disposed) {
      return;
    }
    _transport.dispose();
    _realtime?.dispose();
    _ownedAuth?.dispose();
    _disposed = true;
  }

  JsonMap _resolveInput(
    KiwoomEndpointDefinition endpoint,
    JsonMap input, {
    String? contYn,
    String? nextKey,
  }) {
    final resolved = <String, dynamic>{...input};

    if (contYn != null) {
      resolved['contYn'] = contYn;
    }
    if (nextKey != null) {
      resolved['nextKey'] = nextKey;
    }

    for (final param in endpoint.params) {
      final hasValue =
          resolved.containsKey(param.name) && !_isMissing(resolved[param.name]);
      if (!hasValue && param.defaultValue != null) {
        resolved[param.name] = param.defaultValue;
      }

      final value = resolved[param.name];
      if (param.required && _isMissing(value)) {
        throw KiwoomValidationError(
          'Missing required input `${param.name}` for `${endpoint.methodName}`',
          apiId: endpoint.apiId,
        );
      }
    }

    _normalizeContinuationInput(endpoint, resolved);

    return resolved;
  }

  JsonMap _buildMappedPayload(
      Map<String, String> bodyMap, JsonMap resolvedInput) {
    final mapped = <String, dynamic>{};
    for (final entry in bodyMap.entries) {
      final value = resolvedInput[entry.value];
      if (_isMissing(value)) {
        continue;
      }
      mapped[entry.key] = value.toString();
    }
    return mapped;
  }

  Map<String, String> _buildMappedHeaders(
    Map<String, String> headerMap,
    JsonMap resolvedInput,
  ) {
    final mapped = <String, String>{};
    for (final entry in headerMap.entries) {
      final value = resolvedInput[entry.value];
      if (_isMissing(value)) {
        continue;
      }
      mapped[entry.key] = value.toString();
    }
    return mapped;
  }

  bool _isMissing(Object? value) {
    if (value == null) {
      return true;
    }
    if (value is String) {
      return value.isEmpty;
    }
    return false;
  }

  void _normalizeContinuationInput(
    KiwoomEndpointDefinition endpoint,
    JsonMap resolved,
  ) {
    final rawContYn = resolved['contYn'];
    if (!_isMissing(rawContYn)) {
      if (rawContYn is! String) {
        throw KiwoomValidationError(
          'contYn must be a string value (`Y` or `N`)',
          apiId: endpoint.apiId,
        );
      }

      final normalizedContYn = rawContYn.trim().toUpperCase();
      if (normalizedContYn != 'Y' && normalizedContYn != 'N') {
        throw KiwoomValidationError(
          'contYn must be either `Y` or `N`',
          apiId: endpoint.apiId,
        );
      }
      resolved['contYn'] = normalizedContYn;
    }

    final rawNextKey = resolved['nextKey'];
    if (!_isMissing(rawNextKey) && rawNextKey is! String) {
      resolved['nextKey'] = rawNextKey.toString();
    }
  }

  void _assertNotDisposed() {
    if (_disposed) {
      throw StateError('KiwoomClient has already been disposed.');
    }
  }
}
