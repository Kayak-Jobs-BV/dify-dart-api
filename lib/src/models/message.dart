import 'file_upload.dart';
import 'retriever_resource.dart';
import 'usage.dart';

/// A feedback entry attached to a message.
class MessageFeedback {
  const MessageFeedback({required this.rating});

  /// `"like"`, `"dislike"`, or `null`.
  final String? rating;

  factory MessageFeedback.fromJson(Map<String, dynamic> json) =>
      MessageFeedback(rating: json['rating'] as String?);

  Map<String, dynamic> toJson() => {'rating': rating};
}

/// A historical chat message returned from `GET /messages`.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.inputs,
    required this.query,
    required this.answer,
    required this.messageFiles,
    required this.feedback,
    required this.retrieverResources,
    required this.createdAt,
  });

  final String id;
  final String conversationId;
  final Map<String, dynamic> inputs;
  final String query;
  final String answer;
  final List<MessageFile> messageFiles;
  final MessageFeedback? feedback;
  final List<RetrieverResource> retrieverResources;
  final int createdAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        conversationId: json['conversation_id'] as String,
        inputs: (json['inputs'] as Map?)?.cast<String, dynamic>() ?? {},
        query: json['query'] as String? ?? '',
        answer: json['answer'] as String? ?? '',
        messageFiles: (json['message_files'] as List<dynamic>?)
                ?.map((e) => MessageFile.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        feedback: json['feedback'] != null
            ? MessageFeedback.fromJson(
                json['feedback'] as Map<String, dynamic>)
            : null,
        retrieverResources:
            (json['retriever_resources'] as List<dynamic>?)
                    ?.map((e) => RetrieverResource.fromJson(
                        e as Map<String, dynamic>))
                    .toList() ??
                [],
        createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
      );

  @override
  String toString() => 'ChatMessage(id: $id, query: $query)';
}

/// Paginated response from `GET /messages`.
class MessagesPage {
  const MessagesPage({
    required this.data,
    required this.hasMore,
    required this.limit,
  });

  final List<ChatMessage> data;
  final bool hasMore;
  final int limit;

  factory MessagesPage.fromJson(Map<String, dynamic> json) => MessagesPage(
        data: (json['data'] as List<dynamic>)
            .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
            .toList(),
        hasMore: json['has_more'] as bool? ?? false,
        limit: (json['limit'] as num?)?.toInt() ?? 20,
      );
}

/// The blocking response from `POST /chat-messages`.
class ChatCompletionResponse {
  const ChatCompletionResponse({
    required this.event,
    required this.taskId,
    required this.id,
    required this.messageId,
    required this.conversationId,
    required this.mode,
    required this.answer,
    required this.createdAt,
    this.usage,
    this.retrieverResources,
  });

  final String event;
  final String taskId;
  final String id;
  final String messageId;
  final String conversationId;
  final String mode;
  final String answer;
  final int createdAt;
  final Usage? usage;
  final List<RetrieverResource>? retrieverResources;

  factory ChatCompletionResponse.fromJson(Map<String, dynamic> json) {
    final meta = json['metadata'] as Map<String, dynamic>?;
    return ChatCompletionResponse(
      event: json['event'] as String? ?? 'message',
      taskId: json['task_id'] as String? ?? '',
      id: json['id'] as String? ?? '',
      messageId: json['message_id'] as String? ?? '',
      conversationId: json['conversation_id'] as String? ?? '',
      mode: json['mode'] as String? ?? 'chat',
      answer: json['answer'] as String? ?? '',
      createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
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
  String toString() =>
      'ChatCompletionResponse(messageId: $messageId, answer: $answer)';
}
