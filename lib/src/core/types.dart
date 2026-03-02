typedef JsonMap = Map<String, dynamic>;

enum KiwoomEnv { prod, mock }

extension KiwoomEnvX on KiwoomEnv {
  Uri get baseUri {
    switch (this) {
      case KiwoomEnv.prod:
        return Uri.parse('https://api.kiwoom.com');
      case KiwoomEnv.mock:
        return Uri.parse('https://mockapi.kiwoom.com');
    }
  }
}

class KiwoomResponse<T> {
  KiwoomResponse({
    required this.headers,
    required this.body,
    this.statusCode,
  });

  final Map<String, String> headers;
  final T body;
  final int? statusCode;

  String get contYn {
    final value = headers['cont-yn'] ?? headers['con-yn'];
    if (value == null || value.isEmpty) {
      return 'N';
    }
    return value.toUpperCase();
  }

  String get nextKey => headers['next-key'] ?? '';

  bool get hasContinuation => contYn == 'Y' && nextKey.isNotEmpty;
}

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

class RateLimitOptions {
  const RateLimitOptions({
    this.requestsPerSecond = 2,
    this.burst = 1,
  });

  final double requestsPerSecond;
  final int burst;
}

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

class KiwoomClientOptions {
  const KiwoomClientOptions({
    this.env = KiwoomEnv.mock,
    this.timeout = const Duration(seconds: 30),
    this.retryPolicy = const RetryPolicy(),
    this.rateLimit = const RateLimitOptions(),
    this.orderSafety = const OrderSafetyOptions(),
    this.debug = false,
  });

  final KiwoomEnv env;
  final Duration timeout;
  final RetryPolicy retryPolicy;
  final RateLimitOptions rateLimit;
  final OrderSafetyOptions orderSafety;
  final bool debug;
}
