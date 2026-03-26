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
/// Create a single instance and reuse it across your application:
///
/// ```dart
/// final dify = DifyClient(
///   baseUrl: 'https://api.dify.ai/v1',
///   apiKey: 'your-api-key',
/// );
///
/// // Streaming chat
/// await for (final event in dify.chat.sendMessageStream(
///   query: 'Hello!',
///   user: 'user-1',
/// )) {
///   if (event is MessageChunkEvent) print(event.answer);
/// }
///
/// // Don't forget to dispose when done:
/// dify.close();
/// ```
class DifyClient {
  /// Creates a [DifyClient].
  ///
  /// - [baseUrl]: Full base URL including `/v1`, e.g. `https://api.dify.ai/v1`.
  /// - [apiKey]: Your Dify application API key.
  /// - [httpClient]: Optional custom [http.Client] (useful for testing).
  DifyClient({
    required String baseUrl,
    required String apiKey,
    http.Client? httpClient,
  }) : _raw = DifyHttpClient(
          baseUrl: baseUrl,
          apiKey: apiKey,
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
