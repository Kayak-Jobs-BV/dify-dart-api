import '../client/base_client.dart';
import '../models/annotation.dart';
import '../models/app_info.dart';
import '../models/app_parameters.dart';

/// Wraps application-level informational endpoints.
class AppApi {
  const AppApi(this._client);

  final DifyBaseClient _client;

  /// Returns basic app information (`GET /info`).
  Future<AppInfo> getInfo() async {
    final json = await _client.get('/info');
    return AppInfo.fromJson(json);
  }

  /// Returns app parameter configuration (`GET /parameters`).
  Future<AppParameters> getParameters() async {
    final json = await _client.get('/parameters');
    return AppParameters.fromJson(json);
  }

  /// Returns tool icon metadata (`GET /meta`).
  Future<AppMeta> getMeta() async {
    final json = await _client.get('/meta');
    return AppMeta.fromJson(json);
  }

  /// Returns WebApp settings (`GET /site`).
  Future<AppSite> getSite() async {
    final json = await _client.get('/site');
    return AppSite.fromJson(json);
  }

  /// Returns paginated application feedbacks (`GET /app/feedbacks`).
  Future<AppFeedbacksPage> getFeedbacks({int page = 1, int limit = 20}) async {
    final json = await _client.get(
      '/app/feedbacks',
      queryParameters: {
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );
    return AppFeedbacksPage.fromJson(json);
  }
}
