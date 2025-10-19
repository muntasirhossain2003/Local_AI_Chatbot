import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/chat_session.dart';
import '../models/message.dart';
import '../services/database_service.dart';

final chatSessionsProvider =
    StateNotifierProvider<ChatSessionsNotifier, List<ChatSession>>((ref) {
  return ChatSessionsNotifier();
});

final currentSessionProvider = StateProvider<ChatSession?>((ref) => null);

final availableModelsProvider = StateProvider<List<String>>((ref) => []);

final isStreamingProvider = StateProvider<bool>((ref) => false);

class ChatSessionsNotifier extends StateNotifier<List<ChatSession>> {
  ChatSessionsNotifier() : super([]) {
    loadSessions();
  }

  Future<void> loadSessions() async {
    state = await DatabaseService.getAllChatSessions();
  }

  Future<ChatSession> createNewSession({String model = 'gemma:2b'}) async {
    final now = DateTime.now();
    final session = ChatSession(
      id: const Uuid().v4(),
      title: 'New Chat',
      messages: [],
      createdAt: now,
      updatedAt: now,
      model: model,
    );
    await DatabaseService.saveChatSession(session);
    state = [...state, session];
    return session;
  }

  Future<void> addMessage(String sessionId, Message message) async {
    final sessionIndex = state.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) return;

    final session = state[sessionIndex];
    final updatedMessages = [...session.messages, message];

    // Update title based on first user message
    String title = session.title;
    if (title == 'New Chat' && message.isUser) {
      title = message.content.length > 50
          ? '${message.content.substring(0, 50)}...'
          : message.content;
    }

    final updatedSession = session.copyWith(
      messages: updatedMessages,
      updatedAt: DateTime.now(),
      title: title,
    );

    await DatabaseService.saveChatSession(updatedSession);
    state = [
      for (int i = 0; i < state.length; i++)
        if (i == sessionIndex) updatedSession else state[i]
    ];
  }

  Future<void> updateLastMessage(String sessionId, String content) async {
    final sessionIndex = state.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) return;

    final session = state[sessionIndex];
    if (session.messages.isEmpty) return;

    final messages = [...session.messages];
    final lastMessage = messages.last;
    messages[messages.length - 1] = Message(
      id: lastMessage.id,
      content: content,
      isUser: lastMessage.isUser,
      timestamp: lastMessage.timestamp,
    );

    final updatedSession = session.copyWith(
      messages: messages,
      updatedAt: DateTime.now(),
    );

    state = [
      for (int i = 0; i < state.length; i++)
        if (i == sessionIndex) updatedSession else state[i]
    ];
  }

  Future<void> saveCurrentSession(String sessionId) async {
    final session = state.firstWhere((s) => s.id == sessionId);
    await DatabaseService.saveChatSession(session);
  }

  Future<void> deleteSession(String sessionId) async {
    await DatabaseService.deleteChatSession(sessionId);
    state = state.where((s) => s.id != sessionId).toList();
  }

  Future<void> deleteAllSessions() async {
    await DatabaseService.deleteAllSessions();
    state = [];
  }
}
