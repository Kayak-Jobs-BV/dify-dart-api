/// An annotation (Q&A pair) used for annotation-reply matching.
class Annotation {
  const Annotation({
    required this.id,
    required this.question,
    required this.answer,
    required this.hitCount,
    required this.createdAt,
  });

  final String id;
  final String question;
  final String answer;
  final int hitCount;
  final int createdAt;

  factory Annotation.fromJson(Map<String, dynamic> json) => Annotation(
        id: json['id'] as String,
        question: json['question'] as String,
        answer: json['answer'] as String,
        hitCount: (json['hit_count'] as num?)?.toInt() ?? 0,
        createdAt: (json['created_at'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'answer': answer,
        'hit_count': hitCount,
        'created_at': createdAt,
      };

  @override
  String toString() => 'Annotation(id: $id, question: $question)';
}

/// Paginated response from `GET /apps/annotations`.
class AnnotationsPage {
  const AnnotationsPage({
    required this.data,
    required this.hasMore,
    required this.limit,
    required this.total,
    required this.page,
  });

  final List<Annotation> data;
  final bool hasMore;
  final int limit;
  final int total;
  final int page;

  factory AnnotationsPage.fromJson(Map<String, dynamic> json) =>
      AnnotationsPage(
        data: (json['data'] as List<dynamic>)
            .map((e) => Annotation.fromJson(e as Map<String, dynamic>))
            .toList(),
        hasMore: json['has_more'] as bool? ?? false,
        limit: (json['limit'] as num?)?.toInt() ?? 20,
        total: (json['total'] as num?)?.toInt() ?? 0,
        page: (json['page'] as num?)?.toInt() ?? 1,
      );
}

/// Status of an asynchronous annotation-reply job.
class AnnotationReplyJobStatus {
  const AnnotationReplyJobStatus({
    required this.jobId,
    required this.jobStatus,
    this.errorMsg,
  });

  final String jobId;

  /// `"waiting"`, `"running"`, `"succeeded"`, `"failed"`.
  final String jobStatus;
  final String? errorMsg;

  factory AnnotationReplyJobStatus.fromJson(Map<String, dynamic> json) =>
      AnnotationReplyJobStatus(
        jobId: json['job_id'] as String,
        jobStatus: json['job_status'] as String,
        errorMsg: json['error_msg'] as String?,
      );

  @override
  String toString() =>
      'AnnotationReplyJobStatus(jobId: $jobId, status: $jobStatus)';
}

/// Application feedback entry returned from `GET /app/feedbacks`.
class AppFeedback {
  const AppFeedback({
    required this.id,
    required this.appId,
    required this.conversationId,
    required this.messageId,
    required this.rating,
    required this.content,
    required this.fromSource,
    required this.fromEndUserId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String appId;
  final String conversationId;
  final String messageId;
  final String? rating;
  final String? content;
  final String fromSource;
  final String? fromEndUserId;
  final String createdAt;
  final String updatedAt;

  factory AppFeedback.fromJson(Map<String, dynamic> json) => AppFeedback(
        id: json['id'] as String,
        appId: json['app_id'] as String,
        conversationId: json['conversation_id'] as String,
        messageId: json['message_id'] as String,
        rating: json['rating'] as String?,
        content: json['content'] as String?,
        fromSource: json['from_source'] as String? ?? '',
        fromEndUserId: json['from_end_user_id'] as String?,
        createdAt: json['created_at'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
      );

  @override
  String toString() => 'AppFeedback(id: $id, rating: $rating)';
}

/// Paginated response from `GET /app/feedbacks`.
class AppFeedbacksPage {
  const AppFeedbacksPage({required this.data});

  final List<AppFeedback> data;

  factory AppFeedbacksPage.fromJson(Map<String, dynamic> json) =>
      AppFeedbacksPage(
        data: (json['data'] as List<dynamic>)
            .map((e) => AppFeedback.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
