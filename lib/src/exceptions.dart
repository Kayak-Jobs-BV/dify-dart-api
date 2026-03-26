/// Base class for all Dify client exceptions.
class DifyException implements Exception {
  const DifyException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => statusCode != null
      ? 'DifyException($statusCode): $message'
      : 'DifyException: $message';
}

/// Thrown when the server returns a 4xx/5xx response.
class DifyApiException extends DifyException {
  const DifyApiException(super.message, {required int super.statusCode});
}

/// Thrown when a network-level error occurs.
class DifyNetworkException extends DifyException {
  const DifyNetworkException(super.message, {this.cause});

  final Object? cause;
}
