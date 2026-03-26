import '../client/base_client.dart';
import '../models/chat_event.dart';
import '../models/file_upload.dart';
import '../models/message.dart';
import '../utils/sse_parser.dart';

/// Wraps chat-message endpoints: `POST /chat-messages` and
/// `POST /chat-messages/:task_id/stop`.
class ChatApi {
  const ChatApi(this._client);

  final DifyBaseClient _client;

  /// Sends a chat message and returns the **blocking** (non-streaming) response.
  ///
  /// Pass [responseMode] as `"blocking"` explicitly or leave it — the method
  /// always enforces blocking mode.
  Future<ChatCompletionResponse> sendMessage({
    required String query,
    required String user,
    Map<String, dynamic> inputs = const {},
    String? conversationId,
    List<ChatFile> files = const [],
    bool autoGenerateName = true,
    String? workflowId,
    String? traceId,
  }) async {
    final body = _buildBody(
      query: query,
      user: user,
      inputs: inputs,
      conversationId: conversationId,
      files: files,
      autoGenerateName: autoGenerateName,
      workflowId: workflowId,
      traceId: traceId,
      responseMode: 'blocking',
    );

    final json = await _client.post('/chat-messages', body: body);
    return ChatCompletionResponse.fromJson(json);
  }

  /// Sends a chat message and returns a **streaming** [Stream] of [ChatEvent]s.
  ///
  /// ```dart
  /// final stream = client.chat.sendMessageStream(
  ///   query: 'Hello!',
  ///   user: 'user-1',
  /// );
  /// await for (final event in stream) {
  ///   if (event is MessageChunkEvent) print(event.answer);
  /// }
  /// ```
  Stream<ChatEvent> sendMessageStream({
    required String query,
    required String user,
    Map<String, dynamic> inputs = const {},
    String? conversationId,
    List<ChatFile> files = const [],
    bool autoGenerateName = true,
    String? workflowId,
    String? traceId,
  }) {
    final body = _buildBody(
      query: query,
      user: user,
      inputs: inputs,
      conversationId: conversationId,
      files: files,
      autoGenerateName: autoGenerateName,
      workflowId: workflowId,
      traceId: traceId,
      responseMode: 'streaming',
    );

    return _client
        .postStream('/chat-messages', body: body)
        .transform(sseTransformer());
  }

  /// Stops an ongoing streaming generation.
  ///
  /// [taskId] is obtained from any [ChatEvent.taskId] during the stream.
  Future<void> stopGeneration({
    required String taskId,
    required String user,
  }) async {
    await _client.post(
      '/chat-messages/$taskId/stop',
      body: {'user': user},
    );
  }

  Map<String, dynamic> _buildBody({
    required String query,
    required String user,
    required Map<String, dynamic> inputs,
    required String responseMode,
    required List<ChatFile> files,
    required bool autoGenerateName,
    String? conversationId,
    String? workflowId,
    String? traceId,
  }) {
    return {
      'query': query,
      'user': user,
      'inputs': inputs,
      'response_mode': responseMode,
      if (conversationId != null && conversationId.isNotEmpty)
        'conversation_id': conversationId,
      if (files.isNotEmpty) 'files': files.map((f) => f.toJson()).toList(),
      'auto_generate_name': autoGenerateName,
      if (workflowId != null) 'workflow_id': workflowId,
      if (traceId != null) 'trace_id': traceId,
    };
  }
}
