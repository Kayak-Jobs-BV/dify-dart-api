/// Represents a Dify end-user record.
class EndUser {
  const EndUser({
    required this.id,
    required this.tenantId,
    required this.appId,
    required this.type,
    required this.externalUserId,
    required this.name,
    required this.isAnonymous,
    required this.sessionId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String tenantId;
  final String appId;
  final String type;
  final String externalUserId;
  final String name;
  final bool isAnonymous;
  final String sessionId;
  final String createdAt;
  final String updatedAt;

  factory EndUser.fromJson(Map<String, dynamic> json) => EndUser(
        id: json['id'] as String,
        tenantId: json['tenant_id'] as String,
        appId: json['app_id'] as String,
        type: json['type'] as String,
        externalUserId: json['external_user_id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        isAnonymous: json['is_anonymous'] as bool? ?? false,
        sessionId: json['session_id'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
        updatedAt: json['updated_at'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'tenant_id': tenantId,
        'app_id': appId,
        'type': type,
        'external_user_id': externalUserId,
        'name': name,
        'is_anonymous': isAnonymous,
        'session_id': sessionId,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  @override
  String toString() => 'EndUser(id: $id, name: $name)';
}
