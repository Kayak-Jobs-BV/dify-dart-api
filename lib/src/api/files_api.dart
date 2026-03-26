import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../client/http_client.dart';
import '../exceptions.dart';
import '../models/file_upload.dart';

/// Wraps file upload and preview endpoints.
class FilesApi {
  const FilesApi(this._client);

  final DifyHttpClient _client;

  /// Uploads [bytes] to Dify and returns the resulting [FileUploadResult].
  ///
  /// [filename] should include the extension, e.g. `"photo.jpg"`.
  /// [mimeType] is optional but recommended, e.g. `"image/jpeg"`.
  /// [user] identifies the end-user. Omit in proxy mode.
  Future<FileUploadResult> upload({
    required Uint8List bytes,
    required String filename,
    String? user,
    String? mimeType,
  }) async {
    final token = await _client.resolveToken();
    final uri = _client.buildUri('/files/upload');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: filename,
        contentType: mimeType != null ? _mediaType(mimeType) : null,
      ));

    if (user != null) request.fields['user'] = user;

    final http.StreamedResponse streamed;
    try {
      streamed = await _client.httpClient.send(request);
    } catch (e) {
      throw DifyNetworkException('File upload failed', cause: e);
    }

    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw DifyApiException(body, statusCode: streamed.statusCode);
    }

    return FileUploadResult.fromJson(
      _client.decodeJson(body),
    );
  }

  /// Returns the raw bytes of the preview of [fileId].
  ///
  /// Set [asAttachment] to `true` to force a download disposition.
  Future<Uint8List> preview(String fileId, {bool asAttachment = false}) async {
    final token = await _client.resolveToken();
    final params = asAttachment ? {'as_attachment': 'true'} : null;
    final uri = _client.buildUri('/files/$fileId/preview', params);
    final response = await _client.httpClient.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DifyApiException(response.body, statusCode: response.statusCode);
    }
    return response.bodyBytes;
  }

  // Simple helper — avoids adding mime package dependency.
  http.MediaType? _mediaType(String mimeType) {
    final parts = mimeType.split('/');
    if (parts.length != 2) return null;
    return http.MediaType(parts[0], parts[1]);
  }
}
