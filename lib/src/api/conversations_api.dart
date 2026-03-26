import '../client/base_client.dart';
import '../models/conversation.dart';
import '../models/conversation_variable.dart';
import '../models/message.dart';

/// Wraps all conversation-related endpoints.
class ConversationsApi {
  const ConversationsApi(this._client);

  final DifyBaseClient _client;

  // --------------------------------------------------------------------------
  // Conversations
  // --------------------------------------------------------------------------

  /// Returns a paginated list of conversations for [user].
  Future<ConversationsPage> list({
    required String user,
    String? lastId,
    int limit = 20,
    String sortBy = '-updated_at',
  }) async {
    final params = {
      'user': user,
      'limit': limit.toString(),
      'sort_by': sortBy,
      if (lastId != null) 'last_id': lastId,
    };
    final json =
        await _client.get('/conversations', queryParameters: params);
    return ConversationsPage.fromJson(json);
  }

  /// Deletes [conversationId] for [user].
  Future<void> delete({
    required String conversationId,
    required String user,
  }) async {
    await _client.delete(
      '/conversations/$conversationId',
      body: {'user': user},
    );
  }

  /// Renames [conversationId].
  ///
  /// Pass either [name] or set [autoGenerate] to `true`.
  Future<Conversation> rename({
    required String conversationId,
    required String user,
    String? name,
    bool autoGenerate = false,
  }) async {
    final json = await _client.post(
      '/conversations/$conversationId/name',
      body: {
        'user': user,
        if (name != null) 'name': name,
        'auto_generate': autoGenerate,
      },
    );
    return Conversation.fromJson(json);
  }

  // --------------------------------------------------------------------------
  // Variables
  // --------------------------------------------------------------------------

  /// Retrieves variables captured during [conversationId].
  Future<ConversationVariablesPage> getVariables({
    required String conversationId,
    required String user,
    String? lastId,
    int limit = 20,
    String? variableName,
  }) async {
    final params = {
      'user': user,
      'limit': limit.toString(),
      if (lastId != null) 'last_id': lastId,
      if (variableName != null) 'variable_name': variableName,
    };
    final json = await _client.get(
      '/conversations/$conversationId/variables',
      queryParameters: params,
    );
    return ConversationVariablesPage.fromJson(json);
  }

  /// Updates a single [variableId] inside [conversationId].
  Future<ConversationVariable> updateVariable({
    required String conversationId,
    required String variableId,
    required dynamic value,
    required String user,
  }) async {
    final json = await _client.put(
      '/conversations/$conversationId/variables/$variableId',
      body: {'value': value, 'user': user},
    );
    return ConversationVariable.fromJson(json);
  }

  // --------------------------------------------------------------------------
  // Messages
  // --------------------------------------------------------------------------

  /// Returns paginated chat history for [conversationId].
  Future<MessagesPage> getMessages({
    required String conversationId,
    required String user,
    String? firstId,
    int limit = 20,
  }) async {
    final params = {
      'conversation_id': conversationId,
      'user': user,
      'limit': limit.toString(),
      if (firstId != null) 'first_id': firstId,
    };
    final json =
        await _client.get('/messages', queryParameters: params);
    return MessagesPage.fromJson(json);
  }

  /// Returns suggested follow-up questions for [messageId].
  Future<List<String>> getSuggestedQuestions({
    required String messageId,
    required String user,
  }) async {
    final json = await _client.get(
      '/messages/$messageId/suggested',
      queryParameters: {'user': user},
    );
    return (json['data'] as List<dynamic>).map((e) => e as String).toList();
  }

  /// Submits feedback for [messageId].
  ///
  /// [rating] is `"like"`, `"dislike"`, or `null` to revoke.
  Future<void> submitFeedback({
    required String messageId,
    required String user,
    String? rating,
    String? content,
  }) async {
    await _client.post(
      '/messages/$messageId/feedbacks',
      body: {
        'user': user,
        'rating': rating,
        if (content != null) 'content': content,
      },
    );
  }
}
