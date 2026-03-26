/// Result of a successful file upload.
class FileUploadResult {
  const FileUploadResult({
    required this.id,
    required this.name,
    required this.size,
    required this.extension,
    required this.mimeType,
    required this.createdBy,
    required this.createdAt,
  });

  /// File UUID.
  final String id;

  /// Original file name.
  final String name;

  /// File size in bytes.
  final int size;

  /// File extension (e.g. `"png"`).
  final String extension;

  /// MIME type (e.g. `"image/png"`).
  final String mimeType;

  /// UUID of the end-user that uploaded the file.
  final String createdBy;

  /// Unix timestamp of upload.
  final int createdAt;

  factory FileUploadResult.fromJson(Map<String, dynamic> json) =>
      FileUploadResult(
        id: json['id'] as String,
        name: json['name'] as String,
        size: (json['size'] as num).toInt(),
        extension: json['extension'] as String,
        mimeType: json['mime_type'] as String,
        createdBy: json['created_by'] as String,
        createdAt: (json['created_at'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'size': size,
        'extension': extension,
        'mime_type': mimeType,
        'created_by': createdBy,
        'created_at': createdAt,
      };

  @override
  String toString() => 'FileUploadResult(id: $id, name: $name, size: $size)';
}

/// Describes a file attached to a chat message.
class MessageFile {
  const MessageFile({
    required this.id,
    required this.type,
    required this.url,
    required this.belongsTo,
  });

  final String id;

  /// File type, e.g. `"image"`.
  final String type;

  /// Remote URL to access the file.
  final String url;

  /// `"user"` or `"assistant"`.
  final String belongsTo;

  factory MessageFile.fromJson(Map<String, dynamic> json) => MessageFile(
        id: json['id'] as String,
        type: json['type'] as String,
        url: json['url'] as String,
        belongsTo: json['belongs_to'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'url': url,
        'belongs_to': belongsTo,
      };
}

/// A file reference included in a chat-message *request*.
class ChatFile {
  const ChatFile({
    required this.type,
    required this.transferMethod,
    this.url,
    this.uploadFileId,
  });

  /// `"document"`, `"image"`, `"audio"`, `"video"`, `"custom"`.
  final String type;

  /// `"remote_url"` or `"local_file"`.
  final String transferMethod;

  /// Required when [transferMethod] is `"remote_url"`.
  final String? url;

  /// Required when [transferMethod] is `"local_file"`.
  final String? uploadFileId;

  Map<String, dynamic> toJson() => {
        'type': type,
        'transfer_method': transferMethod,
        if (url != null) 'url': url,
        if (uploadFileId != null) 'upload_file_id': uploadFileId,
      };
}
