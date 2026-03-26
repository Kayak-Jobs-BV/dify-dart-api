import 'dart:async';

/// Abstract interface that every Dify client implementation must satisfy.
///
/// Keeping this interface separate from [DifyHttpClient] allows consumers to
/// provide test doubles without depending on the real HTTP stack.
abstract class DifyBaseClient {
  /// The base URL of your Dify deployment.
  String get baseUrl;

  /// Performs a GET request to [path] with optional [queryParameters].
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  });

  /// Performs a POST request to [path] with a JSON [body].
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  });

  /// Performs a PUT request to [path] with a JSON [body].
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  });

  /// Performs a DELETE request to [path] with an optional JSON [body].
  Future<void> delete(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  });

  /// Performs a POST request and returns a stream of server-sent events.
  Stream<String> postStream(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  });

  /// Releases underlying resources (e.g. the HTTP client).
  void close();
}
