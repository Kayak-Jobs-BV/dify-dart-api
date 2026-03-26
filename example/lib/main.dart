import 'package:dify_dart_client/dify_dart_client.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

void main() => runApp(const DifyExampleApp());

class DifyExampleApp extends StatelessWidget {
  const DifyExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dify Client Demo',
      theme: ThemeData(useMaterial3: true),
      home: const _ChatPage(),
    );
  }
}

class _BubbleWidget extends StatelessWidget {
  final _MessageBubble message;

  const _BubbleWidget({required this.message});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isUser = message.isUser;
    final bg = message.isError
        ? colorScheme.errorContainer
        : isUser
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerHighest;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: message.isStreaming && message.text.isEmpty
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (message.attachmentName != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.attach_file, size: 14),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              message.attachmentName!,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(fontStyle: FontStyle.italic),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Text(
                    message.text,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
      ),
    );
  }
}

class _ChatPage extends StatefulWidget {
  const _ChatPage();

  @override
  State<_ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<_ChatPage> {
  final _baseUrlController =
      TextEditingController(text: 'https://api.dify.ai/v1');
  final _apiKeyController = TextEditingController();
  final _queryController = TextEditingController();

  final List<_MessageBubble> _messages = [];
  bool _loading = false;
  bool _uploading = false;
  DifyClient? _dify;

  // IMPORTANT: conversationId must be sent with every message to continue
  // the same conversation. Omitting it starts a brand-new conversation.
  String? _conversationId;

  // Pending attachment
  FileUploadResult? _uploadedFile;
  String? _pendingFileName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dify Streaming Chat')),
      body: Column(
        children: [
          // Config bar
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _baseUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Base URL',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _apiKeyController,
                    decoration: const InputDecoration(
                      labelText: 'API Key',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                    onChanged: (_) => _dify = null,
                  ),
                ),
              ],
            ),
          ),
          // Messages
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _BubbleWidget(message: msg);
              },
            ),
          ),
          // Attachment chip
          if (_pendingFileName != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  avatar: const Icon(Icons.attach_file, size: 16),
                  label: Text(
                    _pendingFileName!,
                    overflow: TextOverflow.ellipsis,
                  ),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: _clearAttachment,
                ),
              ),
            ),
          // Input row
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  // Attach button
                  _uploading
                      ? const SizedBox(
                          width: 36,
                          height: 36,
                          child: Padding(
                            padding: EdgeInsets.all(6),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          icon: Icon(
                            Icons.attach_file,
                            color: _uploadedFile != null
                                ? Theme.of(context).colorScheme.primary
                                : null,
                          ),
                          tooltip: 'Attach file',
                          onPressed: _loading ? null : _pickAndUpload,
                        ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextField(
                      controller: _queryController,
                      decoration: const InputDecoration(
                        hintText: 'Ask something…',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: _loading ? null : (_) => _sendStreaming(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _loading ? null : _sendStreaming,
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _dify?.close();
    _baseUrlController.dispose();
    _apiKeyController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  void _clearAttachment() {
    setState(() {
      _uploadedFile = null;
      _pendingFileName = null;
    });
  }

  DifyClient _getClient() {
    _dify ??= DifyClient(
      baseUrl: _baseUrlController.text.trim(),
      apiKey: _apiKeyController.text.trim(),
    );
    return _dify!;
  }

  String _mimeFromExt(String ext) {
    switch (ext.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'pdf':
        return 'application/pdf';
      case 'txt':
        return 'text/plain';
      case 'md':
        return 'text/markdown';
      case 'csv':
        return 'text/csv';
      case 'mp3':
        return 'audio/mpeg';
      case 'wav':
        return 'audio/wav';
      case 'mp4':
        return 'video/mp4';
      default:
        return 'application/octet-stream';
    }
  }

  Future<void> _pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles(withData: true);
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    if (file.bytes == null) return;

    setState(() => _uploading = true);

    try {
      final uploaded = await _getClient().files.upload(
            bytes: file.bytes!,
            filename: file.name,
            user: 'demo-user',
            mimeType:
                file.extension != null ? _mimeFromExt(file.extension!) : null,
          );
      setState(() {
        _uploadedFile = uploaded;
        _pendingFileName = file.name;
      });
    } on DifyException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } finally {
      setState(() => _uploading = false);
    }
  }

  Future<void> _sendStreaming() async {
    final query = _queryController.text.trim();
    if (query.isEmpty) return;

    final attachedFile = _uploadedFile;
    final attachedName = _pendingFileName;

    setState(() {
      _loading = true;
      _messages.add(_MessageBubble(
        text: query,
        isUser: true,
        attachmentName: attachedName,
      ));
      _messages.add(_MessageBubble(text: '', isUser: false, isStreaming: true));
      _queryController.clear();
      _uploadedFile = null;
      _pendingFileName = null;
    });

    final client = _getClient();
    final responseBubbleIndex = _messages.length - 1;

    final files = attachedFile != null
        ? [
            ChatFile(
              type: _typeFromMime(attachedFile.mimeType),
              transferMethod: 'local_file',
              uploadFileId: attachedFile.id,
            )
          ]
        : <ChatFile>[];

    try {
      await for (final event in client.chat.sendMessageStream(
        query: query,
        user: 'demo-user',
        conversationId: _conversationId,
        files: files,
      )) {
        debugPrint('[DifyEvent] $event');
        switch (event) {
          case MessageChunkEvent(:final answer, :final conversationId):
            // Capture conversationId so subsequent messages continue this conversation.
            _conversationId ??= conversationId;
            setState(() {
              final updated = _messages[responseBubbleIndex];
              _messages[responseBubbleIndex] = _MessageBubble(
                  text: updated.text + answer,
                  isUser: false,
                  isStreaming: true);
            });
          case MessageEndEvent(:final conversationId):
            _conversationId ??= conversationId;
            setState(() {
              final updated = _messages[responseBubbleIndex];
              _messages[responseBubbleIndex] =
                  _MessageBubble(text: updated.text, isUser: false);
            });
          case ErrorEvent(:final message):
            setState(() {
              _messages[responseBubbleIndex] = _MessageBubble(
                  text: 'Error: $message', isUser: false, isError: true);
            });
          default:
            break;
        }
      }
    } on DifyException catch (e) {
      setState(() {
        _messages[responseBubbleIndex] =
            _MessageBubble(text: 'Error: $e', isUser: false, isError: true);
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  String _typeFromMime(String mimeType) {
    if (mimeType.startsWith('image/')) return 'image';
    if (mimeType.startsWith('audio/')) return 'audio';
    if (mimeType.startsWith('video/')) return 'video';
    if (mimeType == 'application/pdf' ||
        mimeType.startsWith('text/') ||
        mimeType.contains('document') ||
        mimeType.contains('spreadsheet') ||
        mimeType.contains('presentation')) return 'document';
    return 'custom';
  }
}

class _MessageBubble {
  final String text;
  final bool isUser;
  final bool isStreaming;
  final bool isError;
  final String? attachmentName;

  const _MessageBubble({
    required this.text,
    required this.isUser,
    this.isStreaming = false,
    this.isError = false,
    this.attachmentName,
  });
}
