import '../client/base_client.dart';
import '../models/annotation.dart';

/// Wraps annotation CRUD and annotation-reply endpoints.
class AnnotationsApi {
  const AnnotationsApi(this._client);

  final DifyBaseClient _client;

  // --------------------------------------------------------------------------
  // Annotations
  // --------------------------------------------------------------------------

  /// Lists annotations (`GET /apps/annotations`).
  Future<AnnotationsPage> list({int page = 1, int limit = 20}) async {
    final json = await _client.get(
      '/apps/annotations',
      queryParameters: {
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );
    return AnnotationsPage.fromJson(json);
  }

  /// Creates an annotation (`POST /apps/annotations`).
  Future<Annotation> create({
    required String question,
    required String answer,
  }) async {
    final json = await _client.post(
      '/apps/annotations',
      body: {'question': question, 'answer': answer},
    );
    return Annotation.fromJson(json);
  }

  /// Updates an annotation (`PUT /apps/annotations/:id`).
  Future<Annotation> update({
    required String annotationId,
    required String question,
    required String answer,
  }) async {
    final json = await _client.put(
      '/apps/annotations/$annotationId',
      body: {'question': question, 'answer': answer},
    );
    return Annotation.fromJson(json);
  }

  /// Deletes an annotation (`DELETE /apps/annotations/:id`).
  Future<void> delete(String annotationId) async {
    await _client.delete('/apps/annotations/$annotationId');
  }

  // --------------------------------------------------------------------------
  // Annotation-reply settings
  // --------------------------------------------------------------------------

  /// Enables or disables annotation-reply matching.
  ///
  /// [action] must be `"enable"` or `"disable"`.
  /// Returns a [AnnotationReplyJobStatus] with the async job ID.
  Future<AnnotationReplyJobStatus> setAnnotationReply({
    required String action,
    double scoreThreshold = 0.9,
    String? embeddingProviderName,
    String? embeddingModelName,
  }) async {
    assert(action == 'enable' || action == 'disable',
        'action must be "enable" or "disable"');
    final json = await _client.post(
      '/apps/annotation-reply/$action',
      body: {
        'score_threshold': scoreThreshold,
        if (embeddingProviderName != null)
          'embedding_provider_name': embeddingProviderName,
        if (embeddingModelName != null)
          'embedding_model_name': embeddingModelName,
      },
    );
    return AnnotationReplyJobStatus.fromJson(json);
  }

  /// Polls the status of an annotation-reply job.
  ///
  /// [action] must match the action passed to [setAnnotationReply].
  Future<AnnotationReplyJobStatus> getAnnotationReplyStatus({
    required String action,
    required String jobId,
  }) async {
    final json =
        await _client.get('/apps/annotation-reply/$action/status/$jobId');
    return AnnotationReplyJobStatus.fromJson(json);
  }
}
