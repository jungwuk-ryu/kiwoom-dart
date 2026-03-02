class KiwoomApiError implements Exception {
  KiwoomApiError(
    this.message, {
    this.statusCode,
    this.apiId,
    this.requestId,
    this.responseBody,
    this.retryable = false,
    this.cause,
  });

  final String message;
  final int? statusCode;
  final String? apiId;
  final String? requestId;
  final Object? responseBody;
  final bool retryable;
  final Object? cause;

  @override
  String toString() {
    final parts = <String>[message];
    if (statusCode != null) {
      parts.add('status=$statusCode');
    }
    if (apiId != null && apiId!.isNotEmpty) {
      parts.add('apiId=$apiId');
    }
    if (requestId != null && requestId!.isNotEmpty) {
      parts.add('requestId=$requestId');
    }
    return 'KiwoomApiError(${parts.join(', ')})';
  }
}

class KiwoomAuthenticationError extends KiwoomApiError {
  KiwoomAuthenticationError(
    super.message, {
    super.statusCode,
    super.apiId,
    super.requestId,
    super.responseBody,
    super.retryable,
    super.cause,
  });
}

class KiwoomAuthorizationError extends KiwoomApiError {
  KiwoomAuthorizationError(
    super.message, {
    super.statusCode,
    super.apiId,
    super.requestId,
    super.responseBody,
    super.retryable,
    super.cause,
  });
}

class KiwoomValidationError extends KiwoomApiError {
  KiwoomValidationError(
    super.message, {
    super.statusCode,
    super.apiId,
    super.requestId,
    super.responseBody,
    super.retryable,
    super.cause,
  });
}

class KiwoomRateLimitError extends KiwoomApiError {
  KiwoomRateLimitError(
    super.message, {
    super.statusCode,
    super.apiId,
    super.requestId,
    super.responseBody,
    super.retryable = true,
    super.cause,
    this.retryAfter,
  });

  final Duration? retryAfter;
}

class KiwoomServerError extends KiwoomApiError {
  KiwoomServerError(
    super.message, {
    super.statusCode,
    super.apiId,
    super.requestId,
    super.responseBody,
    super.retryable = true,
    super.cause,
  });
}

class KiwoomNetworkError extends KiwoomApiError {
  KiwoomNetworkError(
    super.message, {
    super.statusCode,
    super.apiId,
    super.requestId,
    super.responseBody,
    super.retryable = true,
    super.cause,
  });
}

class KiwoomTimeoutError extends KiwoomApiError {
  KiwoomTimeoutError(
    super.message, {
    super.statusCode,
    super.apiId,
    super.requestId,
    super.responseBody,
    super.retryable = true,
    super.cause,
  });
}
