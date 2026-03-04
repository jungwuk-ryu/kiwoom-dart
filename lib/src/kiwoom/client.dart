import 'package:http/http.dart' as http;
import 'package:kiwoom_open_api_rest/src/auth/kiwoom_auth.dart';
import 'package:kiwoom_open_api_rest/src/auth/token_provider.dart';
import 'package:kiwoom_open_api_rest/src/core/errors.dart';
import 'package:kiwoom_open_api_rest/src/core/http_client.dart';
import 'package:kiwoom_open_api_rest/src/core/types.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/domains/account_domain.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/domains/chart_domain.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/domains/market_domain.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/domains/order_domain.dart';
import 'package:kiwoom_open_api_rest/src/kiwoom/domains/stock_info_domain.dart';

class KiwoomClient {
  KiwoomClient._({
    required TokenProvider tokenProvider,
    required KiwoomClientOptions options,
    required http.Client? httpClient,
    AutoRefreshTokenProvider? refreshableTokenProvider,
    KiwoomAuth? ownedAuth,
  })  : _options = options,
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
  final KiwoomHttpClient _transport;

  StockInfoDomain? _stockInfo;
  MarketDomain? _market;
  ChartDomain? _chart;
  AccountDomain? _account;
  OrderDomain? _order;

  bool _disposed = false;

  OrderSafetyOptions get orderSafety => _options.orderSafety;

  StockInfoDomain get stockInfo => _stockInfo ??= StockInfoDomain(this);
  MarketDomain get market => _market ??= MarketDomain(this);
  ChartDomain get chart => _chart ??= ChartDomain(this);
  AccountDomain get account => _account ??= AccountDomain(this);
  OrderDomain get order => _order ??= OrderDomain(this);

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

  void dispose() {
    if (_disposed) {
      return;
    }
    _transport.dispose();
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
