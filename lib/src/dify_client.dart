import 'package:http/http.dart' as http;

import 'api/annotations_api.dart';
import 'api/app_api.dart';
import 'api/audio_api.dart';
import 'api/chat_api.dart';
import 'api/conversations_api.dart';
import 'api/end_users_api.dart';
import 'api/files_api.dart';
import 'client/http_client.dart';

/// The main entry point for the Dify API client.
///
/// Create a single instance and reuse it across your application.
///
/// ---
///
/// **Direct mode** (calls Dify directly with an API key):
/// ```dart
/// final dify = DifyClient(
///   baseUrl: 'https://api.dify.ai/v1',
///   apiKey: 'your-api-key',
/// );
/// ```
/// ⚠️ Avoid this in Flutter/web apps — the API key is visible to end-users.
///
/// ---
///
/// **Proxy mode** (routes through your own backend, authenticates with a JWT):
/// ```dart
/// // Static token:
/// final dify = DifyClient.proxy(
///   baseUrl: 'https://your-proxy.example.com/v1',
///   jwtToken: 'eyJ...',
/// );
///
/// // Rotating token — recommended for Supabase:
/// final dify = DifyClient.proxy(
///   baseUrl: 'https://your-proxy.example.com/v1',
///   jwtTokenFactory: () async => supabase.auth.currentSession!.accessToken,
/// );
/// ```
///
/// In proxy mode the `user` field is omitted from all request bodies; your
/// proxy injects it from the JWT claims.
class DifyClient {
  /// Creates a [DifyClient] that authenticates directly with a Dify API key.
  ///
  /// ⚠️ **Warning**: The API key is embedded in every request and is visible
  /// to end-users in a Flutter/web app. Use [DifyClient.proxy] for production.
  DifyClient({
    required String baseUrl,
    required String apiKey,
    http.Client? httpClient,
  }) : _raw = DifyHttpClient(
          baseUrl: baseUrl,
          apiKey: apiKey,
          httpClient: httpClient,
        );

  /// Creates a [DifyClient] in proxy mode.
  ///
  /// Provide either a static [jwtToken] or a [jwtTokenFactory] (recommended
  /// when the token can rotate, e.g. Supabase).
  DifyClient.proxy({
    required String baseUrl,
    String? jwtToken,
    JwtTokenFactory? jwtTokenFactory,
    http.Client? httpClient,
  }) : _raw = DifyHttpClient.proxy(
          baseUrl: baseUrl,
          jwtToken: jwtToken,
          jwtTokenFactory: jwtTokenFactory,
          httpClient: httpClient,
        );

  final DifyHttpClient _raw;

  // ---------------------------------------------------------------------------
  // API namespaces
  // ---------------------------------------------------------------------------

  /// Chat message endpoints (`POST /chat-messages`, stop generation).
  late final ChatApi chat = ChatApi(_raw);

  /// Conversation management, history, variables, and message feedback.
  late final ConversationsApi conversations = ConversationsApi(_raw);

  /// File upload and preview.
  late final FilesApi files = FilesApi(_raw);

  /// Speech-to-text and text-to-speech.
  late final AudioApi audio = AudioApi(_raw);

  /// App info, parameters, meta, site, and feedback.
  late final AppApi app = AppApi(_raw);

  /// Annotation CRUD and annotation-reply configuration.
  late final AnnotationsApi annotations = AnnotationsApi(_raw);

  /// End-user lookup.
  late final EndUsersApi endUsers = EndUsersApi(_raw);

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// The underlying [DifyHttpClient], exposed for advanced use cases.
  DifyHttpClient get rawClient => _raw;

  /// Releases the underlying HTTP connection pool.
  ///
  /// Call this when you're done with the client (e.g. in `dispose()`).
  void close() => _raw.close();
}
