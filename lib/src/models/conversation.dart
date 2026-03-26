/// A single conversation summary from `GET /conversations`.
class Conversation {
  const Conversation({
    required this.id,
    required this.name,
    required this.inputs,
    required this.status,
    required this.introduction,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final Map<String, dynamic> inputs;
  final String status;
  final String introduction;
  final int createdAt;
  final int updatedAt;

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        inputs: (json['inputs'] as Map?)?.cast<String, dynamic>() ?? {},
        status: json['status'] as String? ?? '',
        introduction: json['introduction'] as String? ?? '',
        createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
        updatedAt: (json['updated_at'] as num?)?.toInt() ?? 0,
      );

  @override
  String toString() => 'Conversation(id: $id, name: $name)';
}

/// Paginated response from `GET /conversations`.
class ConversationsPage {
  const ConversationsPage({
    required this.data,
    required this.hasMore,
    required this.limit,
  });

  final List<Conversation> data;
  final bool hasMore;
  final int limit;

  factory ConversationsPage.fromJson(Map<String, dynamic> json) =>
      ConversationsPage(
        data: (json['data'] as List<dynamic>)
            .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
            .toList(),
        hasMore: json['has_more'] as bool? ?? false,
        limit: (json['limit'] as num?)?.toInt() ?? 20,
      );
}
