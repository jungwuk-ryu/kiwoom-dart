/// 키움 API 호출 실패의 기본 예외 타입입니다.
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

  /// 오류 핵심 정보(message/status/apiId/requestId)를 문자열로 반환합니다.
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

/// 인증 실패(예: 토큰 누락/만료/유효하지 않음) 예외입니다.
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

/// 권한 부족(접근 거부) 예외입니다.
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

/// 입력값 검증 실패 예외입니다.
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

/// 호출 한도 초과(HTTP 429 등) 예외입니다.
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

/// 서버 오류(HTTP 5xx 등) 예외입니다.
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

/// 네트워크 계층 오류(SocketException 등) 예외입니다.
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

/// 타임아웃 오류 예외입니다.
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
