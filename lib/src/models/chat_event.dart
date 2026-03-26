import 'retriever_resource.dart';
import 'usage.dart';

/// Sealed hierarchy of all SSE events emitted by `/chat-messages` streaming.
///
/// Use pattern matching to handle each event type:
/// ```dart
/// client.chat.sendMessageStream(...).listen((event) {
///   switch (event) {
///     case MessageChunkEvent(:final answer):
///       print(answer);
///     case MessageEndEvent(:final usage):
///       print('done, tokens: ${usage?.totalTokens}');
///     case ErrorEvent(:final message):
///       print('error: $message');
///     default:
///       break;
///   }
/// });
/// ```
sealed class ChatEvent {
  const ChatEvent({required this.taskId});
  final String taskId;
}

// ---------------------------------------------------------------------------
// message — LLM text chunk
// ---------------------------------------------------------------------------

/// A chunk of LLM text output.
final class MessageChunkEvent extends ChatEvent {
  const MessageChunkEvent({
    required super.taskId,
    required this.messageId,
    required this.conversationId,
    required this.answer,
    required this.createdAt,
  });

  final String messageId;
  final String conversationId;

  /// The text fragment for this chunk.
  final String answer;
  final int createdAt;

  factory MessageChunkEvent.fromJson(Map<String, dynamic> json) =>
      MessageChunkEvent(
        taskId: json['task_id'] as String? ?? '',
        messageId: json['message_id'] as String? ?? '',
        conversationId: json['conversation_id'] as String? ?? '',
        answer: json['answer'] as String? ?? '',
        createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
      );

  @override
  String toString() => 'MessageChunkEvent(answer: $answer)';
}

// ---------------------------------------------------------------------------
// message_file — a file created by a tool
// ---------------------------------------------------------------------------

/// A file created by a tool during the response.
final class MessageFileEvent extends ChatEvent {
  const MessageFileEvent({
    required super.taskId,
    required this.id,
    required this.type,
    required this.belongsTo,
    required this.url,
    required this.conversationId,
  });

  final String id;
  final String type;
  final String belongsTo;
  final String url;
  final String conversationId;

  factory MessageFileEvent.fromJson(Map<String, dynamic> json) =>
      MessageFileEvent(
        taskId: json['task_id'] as String? ?? '',
        id: json['id'] as String? ?? '',
        type: json['type'] as String? ?? '',
        belongsTo: json['belongs_to'] as String? ?? '',
        url: json['url'] as String? ?? '',
        conversationId: json['conversation_id'] as String? ?? '',
      );

  @override
  String toString() => 'MessageFileEvent(id: $id, type: $type)';
}

// ---------------------------------------------------------------------------
// message_end — streaming has ended
// ---------------------------------------------------------------------------

/// Signals the end of the streaming response. Contains usage metadata.
final class MessageEndEvent extends ChatEvent {
  const MessageEndEvent({
    required super.taskId,
    required this.messageId,
    required this.conversationId,
    this.usage,
    this.retrieverResources,
  });

  final String messageId;
  final String conversationId;
  final Usage? usage;
  final List<RetrieverResource>? retrieverResources;

  factory MessageEndEvent.fromJson(Map<String, dynamic> json) {
    final meta = json['metadata'] as Map<String, dynamic>?;
    return MessageEndEvent(
      taskId: json['task_id'] as String? ?? '',
      messageId: json['message_id'] as String? ?? json['id'] as String? ?? '',
      conversationId: json['conversation_id'] as String? ?? '',
      usage: meta?['usage'] != null
          ? Usage.fromJson(meta!['usage'] as Map<String, dynamic>)
          : null,
      retrieverResources: (meta?['retriever_resources'] as List<dynamic>?)
          ?.map((e) =>
              RetrieverResource.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  String toString() => 'MessageEndEvent(messageId: $messageId)';
}

// ---------------------------------------------------------------------------
// message_replace — content moderation replacement
// ---------------------------------------------------------------------------

/// The original answer was replaced by the moderation system.
final class MessageReplaceEvent extends ChatEvent {
  const MessageReplaceEvent({
    required super.taskId,
    required this.messageId,
    required this.conversationId,
    required this.answer,
    required this.createdAt,
  });

  final String messageId;
  final String conversationId;
  final String answer;
  final int createdAt;

  factory MessageReplaceEvent.fromJson(Map<String, dynamic> json) =>
      MessageReplaceEvent(
        taskId: json['task_id'] as String? ?? '',
        messageId: json['message_id'] as String? ?? '',
        conversationId: json['conversation_id'] as String? ?? '',
        answer: json['answer'] as String? ?? '',
        createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
      );
}

// ---------------------------------------------------------------------------
// tts_message / tts_message_end — text-to-speech audio chunks
// ---------------------------------------------------------------------------

/// A chunk of base64-encoded MP3 audio for TTS playback.
final class TtsMessageEvent extends ChatEvent {
  const TtsMessageEvent({
    required super.taskId,
    required this.messageId,
    required this.conversationId,
    required this.audio,
    required this.createdAt,
  });

  final String messageId;
  final String conversationId;

  /// Base64-encoded MP3 audio fragment.
  final String audio;
  final int createdAt;

  factory TtsMessageEvent.fromJson(Map<String, dynamic> json) =>
      TtsMessageEvent(
        taskId: json['task_id'] as String? ?? '',
        messageId: json['message_id'] as String? ?? '',
        conversationId: json['conversation_id'] as String? ?? '',
        audio: json['audio'] as String? ?? '',
        createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
      );
}

/// Signals the end of the TTS audio stream.
final class TtsMessageEndEvent extends ChatEvent {
  const TtsMessageEndEvent({
    required super.taskId,
    required this.messageId,
    required this.conversationId,
    required this.createdAt,
  });

  final String messageId;
  final String conversationId;
  final int createdAt;

  factory TtsMessageEndEvent.fromJson(Map<String, dynamic> json) =>
      TtsMessageEndEvent(
        taskId: json['task_id'] as String? ?? '',
        messageId: json['message_id'] as String? ?? '',
        conversationId: json['conversation_id'] as String? ?? '',
        createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
      );
}

// ---------------------------------------------------------------------------
// workflow_started / node_started / node_finished / workflow_finished
// ---------------------------------------------------------------------------

/// A workflow execution has started.
final class WorkflowStartedEvent extends ChatEvent {
  const WorkflowStartedEvent({
    required super.taskId,
    required this.workflowRunId,
    required this.data,
  });

  final String workflowRunId;
  final Map<String, dynamic> data;

  factory WorkflowStartedEvent.fromJson(Map<String, dynamic> json) =>
      WorkflowStartedEvent(
        taskId: json['task_id'] as String? ?? '',
        workflowRunId: json['workflow_run_id'] as String? ?? '',
        data: json['data'] as Map<String, dynamic>? ?? {},
      );
}

/// A workflow node has started executing.
final class NodeStartedEvent extends ChatEvent {
  const NodeStartedEvent({
    required super.taskId,
    required this.workflowRunId,
    required this.data,
  });

  final String workflowRunId;
  final Map<String, dynamic> data;

  factory NodeStartedEvent.fromJson(Map<String, dynamic> json) =>
      NodeStartedEvent(
        taskId: json['task_id'] as String? ?? '',
        workflowRunId: json['workflow_run_id'] as String? ?? '',
        data: json['data'] as Map<String, dynamic>? ?? {},
      );
}

/// A workflow node has finished executing.
final class NodeFinishedEvent extends ChatEvent {
  const NodeFinishedEvent({
    required super.taskId,
    required this.workflowRunId,
    required this.data,
  });

  final String workflowRunId;
  final Map<String, dynamic> data;

  factory NodeFinishedEvent.fromJson(Map<String, dynamic> json) =>
      NodeFinishedEvent(
        taskId: json['task_id'] as String? ?? '',
        workflowRunId: json['workflow_run_id'] as String? ?? '',
        data: json['data'] as Map<String, dynamic>? ?? {},
      );
}

/// A workflow execution has finished.
final class WorkflowFinishedEvent extends ChatEvent {
  const WorkflowFinishedEvent({
    required super.taskId,
    required this.workflowRunId,
    required this.data,
  });

  final String workflowRunId;
  final Map<String, dynamic> data;

  factory WorkflowFinishedEvent.fromJson(Map<String, dynamic> json) =>
      WorkflowFinishedEvent(
        taskId: json['task_id'] as String? ?? '',
        workflowRunId: json['workflow_run_id'] as String? ?? '',
        data: json['data'] as Map<String, dynamic>? ?? {},
      );
}

// ---------------------------------------------------------------------------
// error — streaming error
// ---------------------------------------------------------------------------

/// An error occurred during streaming. The stream will end after this event.
final class ErrorEvent extends ChatEvent {
  const ErrorEvent({
    required super.taskId,
    required this.messageId,
    required this.status,
    required this.code,
    required this.message,
  });

  final String messageId;
  final int status;
  final String code;
  final String message;

  factory ErrorEvent.fromJson(Map<String, dynamic> json) => ErrorEvent(
        taskId: json['task_id'] as String? ?? '',
        messageId: json['message_id'] as String? ?? '',
        status: (json['status'] as num?)?.toInt() ?? 0,
        code: json['code'] as String? ?? '',
        message: json['message'] as String? ?? '',
      );

  @override
  String toString() => 'ErrorEvent($status $code: $message)';
}

// ---------------------------------------------------------------------------
// ping — keep-alive
// ---------------------------------------------------------------------------

/// Keep-alive ping sent every ~10 seconds. Safe to ignore.
final class PingEvent extends ChatEvent {
  const PingEvent() : super(taskId: '');
}

// ---------------------------------------------------------------------------
// unknown — future-proof fallback
// ---------------------------------------------------------------------------

/// An event type that is not yet recognised by this library version.
final class UnknownEvent extends ChatEvent {
  const UnknownEvent({required this.raw}) : super(taskId: '');

  /// The raw decoded JSON map.
  final Map<String, dynamic> raw;
}
