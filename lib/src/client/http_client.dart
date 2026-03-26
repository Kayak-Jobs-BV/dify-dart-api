import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import '../exceptions.dart';
import 'base_client.dart';

/// A function that asynchronously returns the current JWT token.
///
/// Use this when your token can change (e.g. Supabase session refresh):
/// ```dart
/// jwtTokenFactory: () async => supabase.auth.currentSession!.accessToken,
/// ```
typedef JwtTokenFactory = Future<String> Function();

/// Default HTTP implementation of [DifyBaseClient] using the `http` package.
///
/// Compatible with all Dart platforms: Android, iOS, macOS, Windows, Linux,
/// web, and server-side Dart.
class DifyHttpClient implements DifyBaseClient {
  /// Creates a [DifyHttpClient] that authenticates directly with a Dify API key.
  ///
  /// ⚠️ **Warning**: Using an API key directly from a Flutter/web app exposes
  /// it to end-users. For production apps, consider using [DifyHttpClient.proxy]
  /// instead, which routes requests through your own backend.
  DifyHttpClient({
    required this.baseUrl,
    required String apiKey,
    http.Client? httpClient,
  })  : _apiKey = apiKey,
        _jwtToken = null,
        _jwtTokenFactory = null,
        _isProxyMode = false,
        _http = httpClient ?? http.Client() {
    developer.log(
      'DifyHttpClient is using a direct API key. '
      'This is unsafe in a frontend app — the key is visible to end-users. '
      'Use DifyHttpClient.proxy() for production Flutter/web apps.',
      name: 'dify_dart_client',
      level: 900, // WARNING level
    );
  }

  /// Creates a [DifyHttpClient] in proxy mode.
  ///
  /// In proxy mode:
  /// - Sets `Authorization: Bearer <jwt>` instead of `Bearer <apiKey>`.
  /// - The `user` field is **not** sent in request bodies — your proxy
  ///   injects it from the JWT claims.
  ///
  /// Provide either a static [jwtToken] or a [jwtTokenFactory] (recommended
  /// for Supabase, where tokens rotate on refresh):
  ///
  /// ```dart
  /// // Static token:
  /// DifyHttpClient.proxy(baseUrl: '...', jwtToken: 'eyJ...')
  ///
  /// // Rotating token (recommended):
  /// DifyHttpClient.proxy(
  ///   baseUrl: '...',
  ///   jwtTokenFactory: () async => supabase.auth.currentSession!.accessToken,
  /// )
  /// ```
  DifyHttpClient.proxy({
    required this.baseUrl,
    String? jwtToken,
    JwtTokenFactory? jwtTokenFactory,
    http.Client? httpClient,
  })  : assert(
          jwtToken != null || jwtTokenFactory != null,
          'Provide either jwtToken or jwtTokenFactory.',
        ),
        _apiKey = null,
        _jwtToken = jwtToken,
        _jwtTokenFactory = jwtTokenFactory,
        _isProxyMode = true,
        _http = httpClient ?? http.Client();

  @override
  final String baseUrl;

  final String? _apiKey;
  final String? _jwtToken;
  final JwtTokenFactory? _jwtTokenFactory;
  final bool _isProxyMode;
  final http.Client _http;

  // ---------------------------------------------------------------------------
  // Package-private accessors used by FilesApi / AudioApi.
  // ---------------------------------------------------------------------------

  /// Resolves the current bearer token (API key or JWT).
  Future<String> resolveToken() async {
    if (_isProxyMode) {
      if (_jwtTokenFactory != null) return _jwtTokenFactory!();
      return _jwtToken!;
    }
    return _apiKey!;
  }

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

  Future<Map<String, String>> _defaultHeaders([
    Map<String, String>? extra,
  ]) async {
    final token = await resolveToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      ...?extra,
    };
  }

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
        .get(_uri(path, queryParameters), headers: await _defaultHeaders(headers))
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
          headers: await _defaultHeaders(headers),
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
          headers: await _defaultHeaders(headers),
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
      ..headers.addAll(await _defaultHeaders(headers))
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
      ..headers.addAll(await _defaultHeaders({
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
