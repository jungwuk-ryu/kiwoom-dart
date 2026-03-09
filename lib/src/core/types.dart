typedef JsonMap = Map<String, dynamic>;

/// 키움 REST 대상 환경입니다.
enum KiwoomEnv { prod, mock }

extension KiwoomEnvX on KiwoomEnv {
  /// 환경별 기본 API URL을 반환합니다.
  Uri get baseUri {
    switch (this) {
      case KiwoomEnv.prod:
        return Uri.parse('https://api.kiwoom.com');
      case KiwoomEnv.mock:
        return Uri.parse('https://mockapi.kiwoom.com');
    }
  }

  /// 환경별 기본 WebSocket URL을 반환합니다.
  Uri get webSocketUri {
    switch (this) {
      case KiwoomEnv.prod:
        return Uri.parse('wss://api.kiwoom.com:10000/api/dostk/websocket');
      case KiwoomEnv.mock:
        return Uri.parse(
          'wss://mockapi.kiwoom.com:10000/api/dostk/websocket',
        );
    }
  }
}

/// 키움 REST 응답 래퍼입니다.
class KiwoomResponse<T> {
  KiwoomResponse({
    required this.headers,
    required this.body,
    this.statusCode,
  });

  final Map<String, String> headers;
  final T body;
  final int? statusCode;

  /// 응답 헤더의 연속조회 여부(`cont-yn` 또는 `con-yn`)를 반환합니다.
  ///
  /// 값이 없으면 `N`을 반환합니다.
  String get contYn {
    final value = headers['cont-yn'] ?? headers['con-yn'];
    if (value == null || value.isEmpty) {
      return 'N';
    }
    return value.toUpperCase();
  }

  /// 응답 헤더 `next-key` 값을 반환합니다.
  ///
  /// 값이 없으면 빈 문자열을 반환합니다.
  String get nextKey => headers['next-key'] ?? '';

  /// 연속조회 가능 여부를 반환합니다.
  ///
  /// `contYn == 'Y'` 이고 `nextKey`가 비어 있지 않을 때 `true`입니다.
  bool get hasContinuation => contYn == 'Y' && nextKey.isNotEmpty;
}

/// 엔드포인트 입력 파라미터 정의입니다.
class KiwoomEndpointParam {
  const KiwoomEndpointParam({
    required this.name,
    required this.required,
    this.defaultValue,
  });

  final String name;
  final bool required;
  final Object? defaultValue;
}

/// 키움 엔드포인트 메타데이터 정의입니다.
class KiwoomEndpointDefinition {
  const KiwoomEndpointDefinition({
    required this.methodName,
    required this.path,
    required this.apiId,
    required this.provenance,
    required this.bodyMap,
    this.headerParamMap = const <String, String>{},
    this.params = const <KiwoomEndpointParam>[],
  });

  final String methodName;
  final String path;
  final String apiId;
  final EndpointProvenance provenance;
  final Map<String, String> bodyMap;
  final Map<String, String> headerParamMap;
  final List<KiwoomEndpointParam> params;
}

/// 엔드포인트 공식 문서 출처 정보입니다.
class EndpointProvenance {
  const EndpointProvenance({
    required this.source,
    required this.docUrl,
    required this.verifiedAt,
    required this.category,
    required this.trName,
    this.notes = '',
  });

  final String source;
  final String docUrl;
  final String verifiedAt;
  final String category;
  final String trName;
  final String notes;
}

/// 전송 직전으로 정규화된 요청 표현입니다.
class KiwoomPreparedRequest {
  const KiwoomPreparedRequest({
    required this.endpoint,
    required this.resolvedInput,
    required this.body,
    required this.headers,
  });

  final KiwoomEndpointDefinition endpoint;
  final JsonMap resolvedInput;
  final JsonMap body;
  final Map<String, String> headers;
}

/// 속도 제한 설정입니다.
class RateLimitOptions {
  const RateLimitOptions({
    this.requestsPerSecond = 2,
    this.burst = 1,
  });

  final double requestsPerSecond;
  final int burst;
}

/// 재시도 정책입니다.
class RetryPolicy {
  const RetryPolicy({
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 300),
    this.maxDelay = const Duration(seconds: 5),
    this.jitterRatio = 0.2,
  });

  final int maxRetries;
  final Duration baseDelay;
  final Duration maxDelay;
  final double jitterRatio;
}

/// 주문 요청 사전검증 훅 컨텍스트입니다.
class OrderRequestContext {
  const OrderRequestContext({
    required this.apiId,
    required this.payload,
    required this.headers,
    required this.dryRun,
  });

  final String apiId;
  final JsonMap payload;
  final Map<String, String> headers;
  final bool dryRun;
}

typedef BeforeOrderHook = Future<void> Function(OrderRequestContext context);

/// 주문 안전장치 설정입니다.
class OrderSafetyOptions {
  const OrderSafetyOptions({
    this.maxOrderQuantity,
    this.maxOrderAmount,
    this.beforeOrderHook,
  });

  final int? maxOrderQuantity;
  final num? maxOrderAmount;
  final BeforeOrderHook? beforeOrderHook;
}

/// 클라이언트 동작 옵션입니다.
class KiwoomClientOptions {
  const KiwoomClientOptions({
    this.env = KiwoomEnv.mock,
    this.realtimeUri,
    this.timeout = const Duration(seconds: 30),
    this.retryPolicy = const RetryPolicy(),
    this.rateLimit = const RateLimitOptions(),
    this.orderSafety = const OrderSafetyOptions(),
    this.debug = false,
  });

  final KiwoomEnv env;
  final Uri? realtimeUri;
  final Duration timeout;
  final RetryPolicy retryPolicy;
  final RateLimitOptions rateLimit;
  final OrderSafetyOptions orderSafety;
  final bool debug;
}
