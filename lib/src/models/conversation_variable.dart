/// A variable captured during a conversation.
class ConversationVariable {
  const ConversationVariable({
    required this.id,
    required this.name,
    required this.valueType,
    required this.value,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;

  /// E.g. `"string"`, `"number"`, `"object"`, `"json"`.
  final String valueType;

  /// The variable's current value (may be a [String], [num], or [Map]).
  final dynamic value;
  final String description;
  final int createdAt;
  final int updatedAt;

  factory ConversationVariable.fromJson(Map<String, dynamic> json) =>
      ConversationVariable(
        id: json['id'] as String,
        name: json['name'] as String,
        valueType: json['value_type'] as String? ?? 'string',
        value: json['value'],
        description: json['description'] as String? ?? '',
        createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
        updatedAt: (json['updated_at'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'value_type': valueType,
        'value': value,
        'description': description,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  @override
  String toString() =>
      'ConversationVariable(name: $name, valueType: $valueType)';
}

/// Paginated response from `GET /conversations/:id/variables`.
class ConversationVariablesPage {
  const ConversationVariablesPage({
    required this.data,
    required this.hasMore,
    required this.limit,
  });

  final List<ConversationVariable> data;
  final bool hasMore;
  final int limit;

  factory ConversationVariablesPage.fromJson(Map<String, dynamic> json) =>
      ConversationVariablesPage(
        data: (json['data'] as List<dynamic>)
            .map((e) =>
                ConversationVariable.fromJson(e as Map<String, dynamic>))
            .toList(),
        hasMore: json['has_more'] as bool? ?? false,
        limit: (json['limit'] as num?)?.toInt() ?? 20,
      );
}
