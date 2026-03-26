import '../client/base_client.dart';
import '../models/end_user.dart';

/// Wraps end-user endpoints.
class EndUsersApi {
  const EndUsersApi(this._client);

  final DifyBaseClient _client;

  /// Fetches an end-user by [endUserId] (`GET /end-users/:id`).
  Future<EndUser> get(String endUserId) async {
    final json = await _client.get('/end-users/$endUserId');
    return EndUser.fromJson(json);
  }
}
