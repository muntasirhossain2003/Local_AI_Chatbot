import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_provider.dart';
import '../services/ollama_service.dart';
import '../widgets/chat_drawer.dart';
import 'chat_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    // Load available models
    final models = await OllamaService.getAvailableModels();
    ref.read(availableModelsProvider.notifier).state = models;

    // Create initial session if none exists
    final sessions = ref.read(chatSessionsProvider);
    if (sessions.isEmpty) {
      final newSession = await ref
          .read(chatSessionsProvider.notifier)
          .createNewSession(model: models.first);
      ref.read(currentSessionProvider.notifier).state = newSession;
    } else {
      ref.read(currentSessionProvider.notifier).state = sessions.first;
    }
  }

  Future<void> _createNewChat() async {
    final models = ref.read(availableModelsProvider);
    final newSession = await ref
        .read(chatSessionsProvider.notifier)
        .createNewSession(model: models.isNotEmpty ? models.first : 'gemma:2b');
    ref.read(currentSessionProvider.notifier).state = newSession;
  }

  @override
  Widget build(BuildContext context) {
    final currentSession = ref.watch(currentSessionProvider);

    if (currentSession == null) {
      return Scaffold(
        body: Center(
          child: const CircularProgressIndicator()
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(duration: 1200.ms),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: Text(currentSession.title)
            .animate()
            .fadeIn(duration: 300.ms)
            .slideX(begin: -0.2),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await ref.read(chatSessionsProvider.notifier).loadSessions();
            },
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _createNewChat,
            tooltip: 'New Chat',
          ),
        ],
      ),
      drawer: const ChatDrawer(),
      body: ChatScreen(session: currentSession),
    );
  }
}
