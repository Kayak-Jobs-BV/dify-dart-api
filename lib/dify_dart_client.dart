/// A pure Dart client for the Dify API.
///
/// Works on all platforms (mobile, web, desktop, server).
///
/// ## Quick start
///
/// ```dart
/// import 'package:dify_dart_client/dify_dart_client.dart';
///
/// final dify = DifyClient(
///   baseUrl: 'https://api.dify.ai/v1',
///   apiKey: 'your-api-key',
/// );
///
/// // Blocking chat
/// final response = await dify.chat.sendMessage(
///   query: 'Hello!',
///   user: 'user-1',
/// );
/// print(response.answer);
///
/// // Streaming chat
/// await for (final event in dify.chat.sendMessageStream(
///   query: 'Hello!',
///   user: 'user-1',
/// )) {
///   if (event is MessageChunkEvent) print(event.answer);
/// }
///
/// dify.close();
/// ```
library dify_dart_client;

// Core client
export 'src/client/base_client.dart';
export 'src/client/http_client.dart';
export 'src/dify_client.dart';

// Exceptions
export 'src/exceptions.dart';

// API namespaces
export 'src/api/annotations_api.dart';
export 'src/api/app_api.dart';
export 'src/api/audio_api.dart';
export 'src/api/chat_api.dart';
export 'src/api/conversations_api.dart';
export 'src/api/end_users_api.dart';
export 'src/api/files_api.dart';

// Models
export 'src/models/annotation.dart';
export 'src/models/app_info.dart';
export 'src/models/app_parameters.dart';
export 'src/models/chat_event.dart';
export 'src/models/conversation.dart';
export 'src/models/conversation_variable.dart';
export 'src/models/end_user.dart';
export 'src/models/file_upload.dart';
export 'src/models/message.dart';
export 'src/models/retriever_resource.dart';
export 'src/models/usage.dart';
