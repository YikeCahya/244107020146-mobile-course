import 'package:flutter/material.dart';

import '../ai/ai_service.dart';

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key, required this.aiService});

  final AiService aiService;

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final _questionController = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _sending = false;

  @override
  void dispose() {
    _questionController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendQuestion() async {
    final question = _questionController.text.trim();
    if (question.isEmpty || _sending) return;

    final history = _messages
        .where((message) => message.text.isNotEmpty && !message.isError)
        .map(
          (message) => AiChatTurn(
            role: message.isUser ? 'user' : 'model',
            text: message.text,
          ),
        )
        .toList();
    _questionController.clear();
    setState(() {
      _messages.add(_ChatMessage(text: question, isUser: true));
      _messages.add(_ChatMessage(text: '', isUser: false));
      _sending = true;
    });
    _scrollToBottom();

    try {
      await for (final chunk in widget.aiService.ask(
        question,
        history: history,
      )) {
        if (!mounted) return;
        setState(() {
          final answer = _messages.last;
          _messages[_messages.length - 1] = answer.copyWith(
            text: '${answer.text}$chunk',
          );
        });
        _scrollToBottom();
      }
    } on AiServiceException catch (error) {
      if (!mounted) return;
      setState(() {
        _messages[_messages.length - 1] = _messages.last.copyWith(
          text: error.message,
          isError: true,
        );
      });
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'AI chat',
          context: ErrorDescription('while sending a chat question'),
        ),
      );
      if (!mounted) return;
      setState(() {
        _messages[_messages.length - 1] = _messages.last.copyWith(
          text: 'AI sedang bermasalah. Catatan lokal tetap bisa digunakan.',
          isError: true,
        );
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _showApiKeySettings() async {
    final keyController = TextEditingController();
    final key = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pengaturan API AI'),
        content: TextField(
          controller: keyController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Gemini API key',
            helperText: 'Disimpan terenkripsi di perangkat ini.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ''),
            child: const Text('Hapus key'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, keyController.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    keyController.dispose();
    if (key == null || !mounted) return;

    try {
      if (key.isEmpty) {
        await widget.aiService.clearApiKey();
        _showMessage('API key dihapus.');
      } else {
        await widget.aiService.saveApiKey(key);
        _showMessage('API key tersimpan dengan aman.');
      }
    } on AiServiceException catch (error) {
      _showMessage(error.message);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'AI chat',
          context: ErrorDescription('while updating the API key'),
        ),
      );
      _showMessage('Pengaturan API key gagal diperbarui.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Jangan kirim data pribadi. Pertanyaan dikirim ke layanan AI.',
                  ),
                ),
                IconButton(
                  key: const Key('ai-settings-button'),
                  tooltip: 'Pengaturan API AI',
                  onPressed: _sending ? null : _showApiKeySettings,
                  icon: const Icon(Icons.key_outlined),
                ),
              ],
            ),
          ),
          Expanded(
            child: _messages.isEmpty
                ? const Center(
                    child: Text('Tanyakan sesuatu untuk memulai chat.'),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      if (message.text.isEmpty && _sending) {
                        return const Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              key: Key('ai-loading-indicator'),
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      }

                      return Align(
                        alignment: message.isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Card(
                          color: message.isError
                              ? Theme.of(context).colorScheme.errorContainer
                              : message.isUser
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Theme.of(context).colorScheme.surfaceContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(message.text),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('ai-question-field'),
                      controller: _questionController,
                      enabled: !_sending,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: AiService.maxQuestionLength,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendQuestion(),
                      decoration: const InputDecoration(
                        hintText: 'Tulis pertanyaan...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    key: const Key('ai-send-button'),
                    tooltip: 'Kirim pertanyaan',
                    onPressed: _sending ? null : _sendQuestion,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.isUser,
    this.isError = false,
  });

  final String text;
  final bool isUser;
  final bool isError;

  _ChatMessage copyWith({String? text, bool? isError}) {
    return _ChatMessage(
      text: text ?? this.text,
      isUser: isUser,
      isError: isError ?? this.isError,
    );
  }
}
