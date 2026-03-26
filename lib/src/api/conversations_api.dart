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
  ///
  /// [user] is omitted in proxy mode — the proxy resolves the user from the JWT.
  Future<ConversationsPage> list({
    String? user,
    String? lastId,
    int limit = 20,
    String sortBy = '-updated_at',
  }) async {
    final params = {
      if (user != null) 'user': user,
      'limit': limit.toString(),
      'sort_by': sortBy,
      if (lastId != null) 'last_id': lastId,
    };
    final json = await _client.get('/conversations', queryParameters: params);
    return ConversationsPage.fromJson(json);
  }

  /// Deletes [conversationId] for [user].
  ///
  /// [user] is omitted in proxy mode — the proxy resolves the user from the JWT.
  Future<void> delete({
    required String conversationId,
    String? user,
  }) async {
    await _client.delete(
      '/conversations/$conversationId',
      body: {if (user != null) 'user': user},
    );
  }

  /// Renames [conversationId].
  ///
  /// Pass either [name] or set [autoGenerate] to `true`.
  /// [user] is omitted in proxy mode — the proxy resolves the user from the JWT.
  Future<Conversation> rename({
    required String conversationId,
    String? user,
    String? name,
    bool autoGenerate = false,
  }) async {
    final json = await _client.post(
      '/conversations/$conversationId/name',
      body: {
        if (user != null) 'user': user,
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
  ///
  /// [user] is omitted in proxy mode — the proxy resolves the user from the JWT.
  Future<ConversationVariablesPage> getVariables({
    required String conversationId,
    String? user,
    String? lastId,
    int limit = 20,
    String? variableName,
  }) async {
    final params = {
      if (user != null) 'user': user,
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
  ///
  /// [user] is omitted in proxy mode — the proxy resolves the user from the JWT.
  Future<ConversationVariable> updateVariable({
    required String conversationId,
    required String variableId,
    required dynamic value,
    String? user,
  }) async {
    final json = await _client.put(
      '/conversations/$conversationId/variables/$variableId',
      body: {
        'value': value,
        if (user != null) 'user': user,
      },
    );
    return ConversationVariable.fromJson(json);
  }

  // --------------------------------------------------------------------------
  // Messages
  // --------------------------------------------------------------------------

  /// Returns paginated chat history for [conversationId].
  ///
  /// [user] is omitted in proxy mode — the proxy resolves the user from the JWT.
  Future<MessagesPage> getMessages({
    required String conversationId,
    String? user,
    String? firstId,
    int limit = 20,
  }) async {
    final params = {
      'conversation_id': conversationId,
      if (user != null) 'user': user,
      'limit': limit.toString(),
      if (firstId != null) 'first_id': firstId,
    };
    final json = await _client.get('/messages', queryParameters: params);
    return MessagesPage.fromJson(json);
  }

  /// Returns suggested follow-up questions for [messageId].
  ///
  /// [user] is omitted in proxy mode — the proxy resolves the user from the JWT.
  Future<List<String>> getSuggestedQuestions({
    required String messageId,
    String? user,
  }) async {
    final json = await _client.get(
      '/messages/$messageId/suggested',
      queryParameters: {if (user != null) 'user': user},
    );
    return (json['data'] as List<dynamic>).map((e) => e as String).toList();
  }

  /// Submits feedback for [messageId].
  ///
  /// [rating] is `"like"`, `"dislike"`, or `null` to revoke.
  /// [user] is omitted in proxy mode — the proxy resolves the user from the JWT.
  Future<void> submitFeedback({
    required String messageId,
    String? user,
    String? rating,
    String? content,
  }) async {
    await _client.post(
      '/messages/$messageId/feedbacks',
      body: {
        if (user != null) 'user': user,
        'rating': rating,
        if (content != null) 'content': content,
      },
    );
  }
}
