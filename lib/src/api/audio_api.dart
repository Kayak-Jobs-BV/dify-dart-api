import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../client/base_client.dart';
import '../client/http_client.dart';
import '../exceptions.dart';

/// Wraps speech-to-text and text-to-audio endpoints.
class AudioApi {
  const AudioApi(this._client);

  final DifyBaseClient _client;

  /// Transcribes an audio [file] and returns the text.
  ///
  /// [filename] must include the audio extension, e.g. `"recording.mp3"`.
  /// Supported formats: mp3, mp4, mpeg, mpga, m4a, wav, webm (max 15 MB).
  /// [user] identifies the end-user. Omit in proxy mode.
  Future<String> speechToText({
    required Uint8List bytes,
    required String filename,
    String? user,
    String mimeType = 'audio/mpeg',
  }) async {
    final httpClient = _client as DifyHttpClient;
    final token = await httpClient.resolveToken();
    final uri = httpClient.buildUri('/audio-to-text');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: filename,
        contentType: _mediaType(mimeType),
      ));

    if (user != null) request.fields['user'] = user;

    final http.StreamedResponse streamed;
    try {
      streamed = await httpClient.httpClient.send(request);
    } catch (e) {
      throw DifyNetworkException('Speech-to-text request failed', cause: e);
    }

    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw DifyApiException(body, statusCode: streamed.statusCode);
    }
    final json = httpClient.decodeJson(body);
    return json['text'] as String;
  }

  /// Converts [text] (or a Dify [messageId]) to MP3 audio bytes.
  ///
  /// When both are supplied, [messageId] takes priority.
  /// [user] identifies the end-user. Omit in proxy mode.
  Future<Uint8List> textToAudio({
    String? user,
    String? messageId,
    String? text,
  }) async {
    final httpClient = _client as DifyHttpClient;
    final token = await httpClient.resolveToken();
    final uri = httpClient.buildUri('/text-to-audio');
    final response = await httpClient.httpClient.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: httpClient.encodeJson({
        if (user != null) 'user': user,
        if (messageId != null) 'message_id': messageId,
        if (text != null) 'text': text,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw DifyApiException(response.body, statusCode: response.statusCode);
    }
    return response.bodyBytes;
  }

  http.MediaType _mediaType(String mimeType) {
    final parts = mimeType.split('/');
    return parts.length == 2
        ? http.MediaType(parts[0], parts[1])
        : http.MediaType('audio', 'mpeg');
  }
}
