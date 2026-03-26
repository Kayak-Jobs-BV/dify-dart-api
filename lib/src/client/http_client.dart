import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../exceptions.dart';
import 'base_client.dart';

/// Default HTTP implementation of [DifyBaseClient] using the `http` package.
///
/// Compatible with all Dart platforms: Android, iOS, macOS, Windows, Linux,
/// web, and server-side Dart.
class DifyHttpClient implements DifyBaseClient {
  DifyHttpClient({
    required this.baseUrl,
    required String apiKey,
    http.Client? httpClient,
  })  : _apiKey = apiKey,
        _http = httpClient ?? http.Client();

  @override
  final String baseUrl;

  final String _apiKey;
  final http.Client _http;

  // ---------------------------------------------------------------------------
  // Package-private accessors used by FilesApi / AudioApi.
  // ---------------------------------------------------------------------------

  /// The raw API key (used by multipart helpers).
  String get apiKey => _apiKey;

  /// The underlying [http.Client] instance.
  http.Client get httpClient => _http;

  // ---------------------------------------------------------------------------
  // URI helpers
  // ---------------------------------------------------------------------------

  /// Builds a [Uri] for [path] with optional [queryParameters].
  Uri buildUri(String path, [Map<String, String>? queryParameters]) =>
      _uri(path, queryParameters);

  // ---------------------------------------------------------------------------
  // JSON helpers
  // ---------------------------------------------------------------------------

  /// Decodes a JSON string to a [Map].
  Map<String, dynamic> decodeJson(String body) =>
      jsonDecode(body) as Map<String, dynamic>;

  /// Encodes [body] to a JSON string.
  String encodeJson(Map<String, dynamic> body) => jsonEncode(body);

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Map<String, String> _defaultHeaders([Map<String, String>? extra]) => {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        ...?extra,
      };

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final base = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    final relative = path.startsWith('/') ? path.substring(1) : path;
    final uri = Uri.parse('$base$relative');
    return queryParameters != null
        ? uri.replace(queryParameters: queryParameters)
        : uri;
  }

  // ---------------------------------------------------------------------------
  // DifyBaseClient implementation
  // ---------------------------------------------------------------------------

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final response = await _http
        .get(_uri(path, queryParameters), headers: _defaultHeaders(headers))
        .catchError(_wrapNetworkError);
    return _decode(response);
  }

  @override
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final response = await _http
        .post(
          _uri(path),
          headers: _defaultHeaders(headers),
          body: body != null ? jsonEncode(body) : null,
        )
        .catchError(_wrapNetworkError);
    return _decode(response);
  }

  @override
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final response = await _http
        .put(
          _uri(path),
          headers: _defaultHeaders(headers),
          body: body != null ? jsonEncode(body) : null,
        )
        .catchError(_wrapNetworkError);
    return _decode(response);
  }

  @override
  Future<void> delete(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final request = http.Request('DELETE', _uri(path))
      ..headers.addAll(_defaultHeaders(headers))
      ..body = body != null ? jsonEncode(body) : '';

    final streamed = await _http.send(request).catchError(_wrapNetworkError);
    // 204 No Content is a success — don't try to decode the body.
    if (streamed.statusCode >= 200 && streamed.statusCode < 300) return;
    final responseBody = await streamed.stream.bytesToString();
    throw DifyApiException(responseBody, statusCode: streamed.statusCode);
  }

  @override
  Stream<String> postStream(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async* {
    final request = http.Request('POST', _uri(path))
      ..headers.addAll(_defaultHeaders({
        'Accept': 'text/event-stream',
        ...?headers,
      }))
      ..body = body != null ? jsonEncode(body) : '';

    final http.StreamedResponse streamed;
    try {
      streamed = await _http.send(request);
    } catch (e) {
      throw DifyNetworkException('Stream request failed', cause: e);
    }

    _assertStatus(streamed.statusCode, null);

    await for (final chunk in streamed.stream.transform(utf8.decoder)) {
      yield chunk;
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    _assertStatus(response.statusCode, response.body);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  void _assertStatus(int statusCode, String? body) {
    if (statusCode >= 200 && statusCode < 300) return;
    throw DifyApiException(
      body ?? 'HTTP $statusCode',
      statusCode: statusCode,
    );
  }

  Never _wrapNetworkError(Object error) {
    throw DifyNetworkException('Network error', cause: error);
  }

  @override
  void close() => _http.close();
}
