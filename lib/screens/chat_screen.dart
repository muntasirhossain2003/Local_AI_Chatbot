import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/chat_session.dart';
import '../models/message.dart';
import '../providers/chat_provider.dart';
import '../services/ollama_service.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final ChatSession session;

  const ChatScreen({super.key, required this.session});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  late ChatSession _session;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
  }

  @override
  void didUpdateWidget(ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session.id != widget.session.id) {
      _session = widget.session;
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Add user message
    final userMessage = Message(
      id: const Uuid().v4(),
      content: text.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );

    await ref
        .read(chatSessionsProvider.notifier)
        .addMessage(_session.id, userMessage);

    _scrollToBottom();

    // Add placeholder for AI response
    final aiMessage = Message(
      id: const Uuid().v4(),
      content: '',
      isUser: false,
      timestamp: DateTime.now(),
    );

    await ref
        .read(chatSessionsProvider.notifier)
        .addMessage(_session.id, aiMessage);

    ref.read(isStreamingProvider.notifier).state = true;

    // Get AI response
    final sessions = ref.read(chatSessionsProvider);
    final currentSession = sessions.firstWhere((s) => s.id == _session.id);

    try {
      String fullResponse = '';
      await for (var chunk in OllamaService.sendMessage(
        message: text,
        model: currentSession.model,
        conversationHistory:
            currentSession.messages.where((m) => m.id != aiMessage.id).toList(),
        systemPrompt: currentSession.systemPrompt,
      )) {
        fullResponse += chunk;
        await ref
            .read(chatSessionsProvider.notifier)
            .updateLastMessage(_session.id, fullResponse);
        _scrollToBottom();
      }

      // Save final state
      await ref
          .read(chatSessionsProvider.notifier)
          .saveCurrentSession(_session.id);
    } catch (e) {
      await ref
          .read(chatSessionsProvider.notifier)
          .updateLastMessage(_session.id, 'Error: ${e.toString()}');
    } finally {
      ref.read(isStreamingProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(chatSessionsProvider);
    final currentSession = sessions.firstWhere(
      (s) => s.id == _session.id,
      orElse: () => _session,
    );
    final isStreaming = ref.watch(isStreamingProvider);

    return Column(
      children: [
        Expanded(
          child: currentSession.messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 64,
                        color: Colors.grey[400],
                      )
                          .animate(onPlay: (controller) => controller.repeat())
                          .shimmer(
                              duration: 2000.ms, color: Colors.blue.shade100)
                          .shake(duration: 1000.ms, delay: 2000.ms),
                      const SizedBox(height: 16),
                      Text(
                        'Start a conversation',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: currentSession.messages.length,
                  itemBuilder: (context, index) {
                    final message = currentSession.messages[index];
                    final isLastMessage =
                        index == currentSession.messages.length - 1;
                    return MessageBubble(
                      message: message,
                      isStreaming:
                          isStreaming && isLastMessage && !message.isUser,
                    );
                  },
                ),
        ),
        MessageInput(
          onSend: _sendMessage,
          enabled: !isStreaming,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
