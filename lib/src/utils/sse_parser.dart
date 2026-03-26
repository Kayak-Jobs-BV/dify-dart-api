import 'dart:async';
import 'dart:convert';

import '../models/chat_event.dart';

/// Transforms a raw `Stream<String>` of SSE bytes into typed [ChatEvent]s.
///
/// Handles:
/// - Lines prefixed with `data: `
/// - Multi-line chunks that may contain multiple events
/// - `data: [DONE]` termination sentinel
/// - Empty / ping lines
StreamTransformer<String, ChatEvent> sseTransformer() =>
    StreamTransformer.fromBind(_parseSse);

Stream<ChatEvent> _parseSse(Stream<String> input) async* {
  // Buffer lines across arbitrary TCP chunks.
  final buffer = StringBuffer();

  await for (final chunk in input) {
    buffer.write(chunk);
    final text = buffer.toString();
    buffer.clear();

    // Split on newlines but keep track of whether the last line was complete.
    final lines = text.split('\n');

    // If the chunk didn't end with '\n', the last element is incomplete —
    // put it back in the buffer.
    final lastComplete =
        text.endsWith('\n') ? lines.length : lines.length - 1;
    if (!text.endsWith('\n')) {
      buffer.write(lines.last);
    }

    for (var i = 0; i < lastComplete; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      if (line == 'data: [DONE]') return;

      final jsonStr =
          line.startsWith('data: ') ? line.substring(6) : line;

      Map<String, dynamic> json;
      try {
        json = jsonDecode(jsonStr) as Map<String, dynamic>;
      } catch (_) {
        // Ignore malformed lines (e.g. comment lines starting with ':').
        continue;
      }

      yield _parseEvent(json);
    }
  }
}

ChatEvent _parseEvent(Map<String, dynamic> json) {
  final event = json['event'] as String?;
  return switch (event) {
    'message' => MessageChunkEvent.fromJson(json),
    'message_file' => MessageFileEvent.fromJson(json),
    'message_end' => MessageEndEvent.fromJson(json),
    'message_replace' => MessageReplaceEvent.fromJson(json),
    'tts_message' => TtsMessageEvent.fromJson(json),
    'tts_message_end' => TtsMessageEndEvent.fromJson(json),
    'workflow_started' => WorkflowStartedEvent.fromJson(json),
    'node_started' => NodeStartedEvent.fromJson(json),
    'node_finished' => NodeFinishedEvent.fromJson(json),
    'workflow_finished' => WorkflowFinishedEvent.fromJson(json),
    'error' => ErrorEvent.fromJson(json),
    'ping' => const PingEvent(),
    _ => UnknownEvent(raw: json),
  };
}
