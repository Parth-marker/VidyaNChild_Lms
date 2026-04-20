import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:markdown_widget/markdown_widget.dart';
import 'package:provider/provider.dart';
import 'package:typewritertext/typewritertext.dart';

import 'package:lms_project/features/student_services/gemini_provider.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

class AiAssistantView extends StatefulWidget {
  const AiAssistantView({
    super.key,
    required this.title,
    required this.bottomNavigation,
    required this.welcomeMessage,
    this.hintText = 'Ask me anything...',
    this.connectingLabel = 'Connecting to tutor...',
    this.typingLabel = 'Assistant is typing...',
  });

  final String title;
  final Widget bottomNavigation;
  final String welcomeMessage;
  final String hintText;
  final String connectingLabel;
  final String typingLabel;

  @override
  State<AiAssistantView> createState() => _AiAssistantViewState();
}

class _AiAssistantViewState extends State<AiAssistantView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _messages.add(_ChatMessage(text: widget.welcomeMessage, isUser: false));
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isLoading) return;
    final gemini = context.read<GeminiProvider>();

    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _isLoading = true;
      _messageController.clear();
    });

    _scrollToBottom();

    String aiResponse = '';
    final aiMessageIndex = _messages.length;
    setState(() {
      _messages.add(
        _ChatMessage(
          text: '',
          isUser: false,
          isLoading: true,
          isStreaming: true,
        ),
      );
    });

    try {
      await for (final chunk in gemini.stream(text)) {
        aiResponse += chunk;
        setState(() {
          _messages[aiMessageIndex] = _ChatMessage(
            text: aiResponse,
            isUser: false,
            isStreaming: true,
          );
        });
        _scrollToBottom();
      }
    } catch (e) {
      setState(() {
        _messages[aiMessageIndex] = _ChatMessage(
          text: 'Sorry, I encountered an error: $e',
          isUser: false,
        );
      });
    } finally {
      setState(() {
        if (aiResponse.isNotEmpty) {
          _messages[aiMessageIndex] = _ChatMessage(
            text: aiResponse,
            isUser: false,
          );
        }
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              children: [
                AppSurfaceCard(
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: AppColors.heroGradient,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.welcomeMessage,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.mutedInk),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      return _AssistantBubble(
                        message: _messages[index],
                        typingLabel: widget.typingLabel,
                        connectingLabel: widget.connectingLabel,
                      );
                    },
                  ),
                ),
                _ChatComposer(
                  controller: _messageController,
                  onSend: _sendMessage,
                  isLoading: _isLoading,
                  hintText: _isLoading
                      ? 'AI is responding...'
                      : widget.hintText,
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.bottomNavigation,
    );
  }
}

class _ChatMessage {
  _ChatMessage({
    required this.text,
    required this.isUser,
    this.isLoading = false,
    this.isStreaming = false,
  });

  final String text;
  final bool isUser;
  final bool isLoading;
  final bool isStreaming;
}

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({
    required this.message,
    required this.typingLabel,
    required this.connectingLabel,
  });

  final _ChatMessage message;
  final String typingLabel;
  final String connectingLabel;

  @override
  Widget build(BuildContext context) {
    final background = message.isUser
        ? AppColors.primary
        : Colors.white.withValues(alpha: 0.9);
    final foreground = message.isUser ? Colors.white : AppColors.ink;

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 14,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: message.isUser
            ? Text(
                message.text,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: foreground),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.isLoading && message.text.isEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          connectingLabel,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: foreground),
                        ),
                      ],
                    )
                  else
                    MarkdownBlock(data: message.text, selectable: true),
                  if (!message.isLoading && message.text.trim().isNotEmpty)
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: 'Copy response',
                        icon: const Icon(Icons.copy_rounded, size: 20),
                        color: AppColors.mutedInk,
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: message.text),
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Response copied'),
                              duration: Duration(milliseconds: 1200),
                            ),
                          );
                        },
                      ),
                    ),
                  if (message.isStreaming)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TypeWriter.text(
                        typingLabel,
                        duration: const Duration(milliseconds: 35),
                        repeat: true,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _ChatComposer extends StatelessWidget {
  const _ChatComposer({
    required this.controller,
    required this.onSend,
    required this.isLoading,
    required this.hintText,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isLoading;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: AppSurfaceCard(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isLoading,
                onSubmitted: (_) => onSend(),
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: hintText,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: isLoading ? null : onSend,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isLoading ? AppColors.line : AppColors.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.white,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
