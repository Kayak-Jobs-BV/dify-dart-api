import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

import 'package:dify_dart_client/dify_dart_client.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

DifyClient _client(http.Client mock) => DifyClient(
      baseUrl: 'https://api.dify.ai/v1',
      apiKey: 'test-key',
      httpClient: mock,
    );

/// A minimal [http.Client] that intercepts [send] for streaming responses.
class _StreamClient extends http.BaseClient {
  _StreamClient(this._handler);

  final Future<http.StreamedResponse> Function(http.BaseRequest) _handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      _handler(request);
}

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status,
        headers: {'content-type': 'application/json'});

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  // -------------------------------------------------------------------------
  // DifyHttpClient — low level
  // -------------------------------------------------------------------------
  group('DifyHttpClient', () {
    late DifyHttpClient client;

    setUp(() {
      client = DifyHttpClient(
        baseUrl: 'https://api.dify.ai/v1',
        apiKey: 'test-key',
        httpClient: MockClient((request) async {
          if (request.url.path.endsWith('/ping')) {
            return _json({'pong': true});
          }
          return http.Response('Not Found', 404);
        }),
      );
    });

    tearDown(() => client.close());

    test('GET returns decoded JSON', () async {
      final result = await client.get('/ping');
      expect(result['pong'], isTrue);
    });

    test('GET 404 throws DifyApiException', () async {
      expect(() => client.get('/missing'), throwsA(isA<DifyApiException>()));
    });

    test('Authorization header is Bearer token', () async {
      late http.BaseRequest captured;
      final c = DifyHttpClient(
        baseUrl: 'https://api.dify.ai/v1',
        apiKey: 'my-secret',
        httpClient: MockClient((req) async {
          captured = req;
          return _json({});
        }),
      );
      await c.get('/any');
      expect(captured.headers['Authorization'], equals('Bearer my-secret'));
      c.close();
    });

    test('PUT encodes body as JSON', () async {
      late http.BaseRequest captured;
      final c = DifyHttpClient(
        baseUrl: 'https://api.dify.ai/v1',
        apiKey: 'k',
        httpClient: MockClient((req) async {
          captured = req;
          return _json({'ok': true});
        }),
      );
      await c.put('/anything', body: {'foo': 'bar'});
      expect(
        jsonDecode((captured as http.Request).body),
        equals({'foo': 'bar'}),
      );
      c.close();
    });
  });

  // -------------------------------------------------------------------------
  // SSE parser
  // -------------------------------------------------------------------------
  group('SSE parser / streaming chat', () {
    _StreamClient sseClient(String body) => _StreamClient(
          (_) async => http.StreamedResponse(
            Stream.value(utf8.encode(body)),
            200,
            headers: {'content-type': 'text/event-stream'},
          ),
        );

    test('parses multiple data: lines emitted in one chunk', () async {
      const raw = 'data: {"event":"message","task_id":"t1",'
          '"message_id":"m1","conversation_id":"c1","answer":"Hi","created_at":1}\n'
          'data: {"event":"message_end","task_id":"t1",'
          '"message_id":"m1","conversation_id":"c1","metadata":{}}\n';

      final dify = _client(sseClient(raw));
      final events =
          await dify.chat.sendMessageStream(query: 'hi', user: 'u1').toList();
      expect(events, hasLength(2));
      expect(events[0], isA<MessageChunkEvent>());
      expect((events[0] as MessageChunkEvent).answer, equals('Hi'));
      expect(events[1], isA<MessageEndEvent>());
      dify.close();
    });

    test('handles data: [DONE] sentinel', () async {
      const raw =
          'data: {"event":"message","task_id":"","message_id":"","conversation_id":"","answer":"x","created_at":0}\n'
          'data: [DONE]\n'
          'data: {"event":"message","task_id":"","message_id":"","conversation_id":"","answer":"should-not-appear","created_at":0}\n';

      final dify = _client(sseClient(raw));
      final events =
          await dify.chat.sendMessageStream(query: 'hi', user: 'u1').toList();
      expect(events, hasLength(1));
      dify.close();
    });

    test('unknown events produce UnknownEvent', () async {
      const raw =
          'data: {"event":"future_event","task_id":"","some_field":"val"}\n';

      final dify = _client(sseClient(raw));
      final events =
          await dify.chat.sendMessageStream(query: 'hi', user: 'u1').toList();
      expect(events.single, isA<UnknownEvent>());
      dify.close();
    });
  });

  // -------------------------------------------------------------------------
  // ChatApi — blocking
  // -------------------------------------------------------------------------
  group('ChatApi.sendMessage (blocking)', () {
    test('returns ChatCompletionResponse', () async {
      final dify = _client(MockClient((req) async => _json({
            'event': 'message',
            'task_id': 'task-1',
            'id': 'id-1',
            'message_id': 'msg-1',
            'conversation_id': 'conv-1',
            'mode': 'chat',
            'answer': 'The answer is 42.',
            'metadata': {},
            'created_at': 1700000000,
          })));

      final resp = await dify.chat
          .sendMessage(query: 'What is the answer?', user: 'u1');
      expect(resp.answer, equals('The answer is 42.'));
      expect(resp.messageId, equals('msg-1'));
      dify.close();
    });
  });

  // -------------------------------------------------------------------------
  // ConversationsApi
  // -------------------------------------------------------------------------
  group('ConversationsApi', () {
    test('list parses ConversationsPage', () async {
      final dify = _client(MockClient((req) async => _json({
            'limit': 20,
            'has_more': false,
            'data': [
              {
                'id': 'conv-1',
                'name': 'Chat 1',
                'inputs': {},
                'status': 'normal',
                'introduction': '',
                'created_at': 1700000000,
                'updated_at': 1700000000,
              }
            ],
          })));

      final page = await dify.conversations.list(user: 'u1');
      expect(page.data, hasLength(1));
      expect(page.data.first.name, equals('Chat 1'));
      dify.close();
    });

    test('getSuggestedQuestions returns list of strings', () async {
      final dify = _client(MockClient((req) async => _json({
            'result': 'success',
            'data': ['What else?', 'Tell me more.'],
          })));

      final suggestions = await dify.conversations
          .getSuggestedQuestions(messageId: 'm1', user: 'u1');
      expect(suggestions, equals(['What else?', 'Tell me more.']));
      dify.close();
    });
  });

  // -------------------------------------------------------------------------
  // AppApi
  // -------------------------------------------------------------------------
  group('AppApi', () {
    test('getInfo parses AppInfo', () async {
      final dify = _client(MockClient((req) async => _json({
            'name': 'My App',
            'description': 'An app',
            'tags': ['tag1'],
            'mode': 'chat',
            'author_name': 'Alice',
          })));

      final info = await dify.app.getInfo();
      expect(info.name, equals('My App'));
      expect(info.tags, contains('tag1'));
      dify.close();
    });
  });

  // -------------------------------------------------------------------------
  // AnnotationsApi
  // -------------------------------------------------------------------------
  group('AnnotationsApi', () {
    test('create returns Annotation', () async {
      final dify = _client(MockClient((req) async => _json({
            'id': 'ann-1',
            'question': 'Who are you?',
            'answer': 'I am Dify.',
            'hit_count': 0,
            'created_at': 1700000000,
          })));

      final ann = await dify.annotations
          .create(question: 'Who are you?', answer: 'I am Dify.');
      expect(ann.id, equals('ann-1'));
      dify.close();
    });

    test('delete sends DELETE request', () async {
      var method = '';
      final dify = _client(MockClient((req) async {
        method = req.method;
        return http.Response('', 204);
      }));

      await dify.annotations.delete('ann-1');
      expect(method, equals('DELETE'));
      dify.close();
    });
  });

  // -------------------------------------------------------------------------
  // EndUsersApi
  // -------------------------------------------------------------------------
  group('EndUsersApi', () {
    test('get parses EndUser', () async {
      final dify = _client(MockClient((req) async => _json({
            'id': 'user-uuid',
            'tenant_id': 'tenant-uuid',
            'app_id': 'app-uuid',
            'type': 'service_api',
            'external_user_id': 'abc-123',
            'name': 'Alice',
            'is_anonymous': false,
            'session_id': 'abc-123',
            'created_at': '2024-01-01T00:00:00Z',
            'updated_at': '2024-01-01T00:00:00Z',
          })));

      final user = await dify.endUsers.get('user-uuid');
      expect(user.name, equals('Alice'));
      expect(user.isAnonymous, isFalse);
      dify.close();
    });
  });

  // -------------------------------------------------------------------------
  // Model serialisation round-trips
  // -------------------------------------------------------------------------
  group('Models', () {
    test('Usage fromJson/toJson round-trip', () {
      final json = {
        'prompt_tokens': 100,
        'completion_tokens': 50,
        'total_tokens': 150,
        'currency': 'USD',
        'latency': 1.23,
      };
      final usage = Usage.fromJson(json);
      expect(usage.totalTokens, equals(150));
      expect(usage.latency, closeTo(1.23, 0.001));
      expect(usage.toJson()['total_tokens'], equals(150));
    });

    test('Conversation fromJson', () {
      final conv = Conversation.fromJson({
        'id': 'c1',
        'name': 'Test',
        'inputs': {},
        'status': 'normal',
        'introduction': '',
        'created_at': 1700000000,
        'updated_at': 1700000001,
      });
      expect(conv.id, equals('c1'));
      expect(conv.updatedAt, equals(1700000001));
    });

    test('ConversationVariable fromJson', () {
      final v = ConversationVariable.fromJson({
        'id': 'v1',
        'name': 'customer_name',
        'value_type': 'string',
        'value': 'John',
        'description': 'Name',
        'created_at': 1700000000,
        'updated_at': 1700000000,
      });
      expect(v.name, equals('customer_name'));
      expect(v.value, equals('John'));
    });

    test('ChatCompletionResponse fromJson', () {
      final resp = ChatCompletionResponse.fromJson({
        'event': 'message',
        'task_id': 't1',
        'id': 'i1',
        'message_id': 'm1',
        'conversation_id': 'c1',
        'mode': 'chat',
        'answer': 'Hello!',
        'created_at': 1700000000,
        'metadata': {
          'usage': {
            'prompt_tokens': 10,
            'completion_tokens': 5,
            'total_tokens': 15,
          }
        },
      });
      expect(resp.answer, equals('Hello!'));
      expect(resp.usage?.totalTokens, equals(15));
    });
  });
}
