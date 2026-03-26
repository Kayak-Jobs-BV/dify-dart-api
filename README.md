# dify_dart_client

A pure Dart client for the [Dify](https://dify.ai) API.

Works on **all platforms**: Android, iOS, macOS, Windows, Linux, Web, and
server-side Dart — no Flutter dependency required.

Almost entirely created with Claude Code, only small adjustments were needed.

## Installation

```yaml
dependencies:
  dify_dart_client:
    path: ../dify-dart-client   # or pub.dev once published
```

## Quick start

```dart
import 'package:dify_dart_client/dify_dart_client.dart';

void main() async {
  final client = DifyHttpClient(
    baseUrl: 'https://api.dify.ai/v1',
    apiKey: 'your-api-key',
  );

  final result = await client.get('/info');
  print(result);

  client.close();
}
```

## Streaming (SSE)

```dart
final stream = client.postStream(
  '/chat-messages',
  body: {'query': 'Hello', 'user': 'user-123', 'response_mode': 'streaming'},
);

await for (final chunk in stream) {
  stdout.write(chunk);
}
```

## Error handling

```dart
try {
  await client.get('/protected');
} on DifyApiException catch (e) {
  print('API error ${e.statusCode}: ${e.message}');
} on DifyNetworkException catch (e) {
  print('Network error: ${e.message}');
}
```

## Architecture

| File | Purpose |
|---|---|
| `lib/src/client/base_client.dart` | Abstract interface (`DifyBaseClient`) |
| `lib/src/client/http_client.dart` | Default implementation (`DifyHttpClient`) |
| `lib/src/exceptions.dart` | Typed exception hierarchy |
| `lib/src/utils/logger.dart` | Optional debug logger |
