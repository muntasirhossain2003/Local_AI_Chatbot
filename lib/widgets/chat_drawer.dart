import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/chat_provider.dart';

class ChatDrawer extends ConsumerWidget {
  const ChatDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(chatSessionsProvider);
    final currentSession = ref.watch(currentSessionProvider);

    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.chat, size: 48, color: Colors.white)
                    .animate()
                    .scale(duration: 600.ms, curve: Curves.elasticOut)
                    .fadeIn(),
                const SizedBox(height: 8),
                const Text(
                  'Chat History',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2),
              ],
            ),
          ),
          // New Chat Button
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton.icon(
              onPressed: () async {
                final models = ref.read(availableModelsProvider);
                final newSession = await ref
                    .read(chatSessionsProvider.notifier)
                    .createNewSession(
                        model: models.isNotEmpty ? models.first : 'gemma:2b');
                ref.read(currentSessionProvider.notifier).state = newSession;
                if (context.mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.add),
              label: const Text('New Chat'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            )
                .animate()
                .fadeIn(delay: 300.ms)
                .slideY(begin: -0.3, duration: 400.ms),
          ),
          const Divider(height: 1),
          Expanded(
            child: sessions.isEmpty
                ? const Center(
                    child: Text('No chat history'),
                  )
                : ListView.builder(
                    itemCount: sessions.length,
                    itemBuilder: (context, index) {
                      final session = sessions[index];
                      final isSelected = currentSession?.id == session.id;
                      return ListTile(
                        selected: isSelected,
                        leading: const Icon(Icons.chat_bubble_outline),
                        title: Text(
                          session.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          DateFormat('MMM d, yyyy h:mm a')
                              .format(session.updatedAt),
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, size: 20),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Chat'),
                                content: const Text(
                                    'Are you sure you want to delete this chat?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await ref
                                  .read(chatSessionsProvider.notifier)
                                  .deleteSession(session.id);

                              // If deleted session was current, select another
                              if (isSelected) {
                                final remaining =
                                    ref.read(chatSessionsProvider);
                                if (remaining.isNotEmpty) {
                                  ref
                                      .read(currentSessionProvider.notifier)
                                      .state = remaining.first;
                                } else {
                                  // Create new session if none left
                                  final models =
                                      ref.read(availableModelsProvider);
                                  final newSession = await ref
                                      .read(chatSessionsProvider.notifier)
                                      .createNewSession(
                                          model: models.isNotEmpty
                                              ? models.first
                                              : 'gemma:2b');
                                  ref
                                      .read(currentSessionProvider.notifier)
                                      .state = newSession;
                                }
                              }
                            }
                          },
                        ),
                        onTap: () {
                          ref.read(currentSessionProvider.notifier).state =
                              session;
                          Navigator.pop(context);
                        },
                      )
                          .animate(key: ValueKey(session.id))
                          .fadeIn(
                            duration: 400.ms,
                            delay: Duration(milliseconds: 50 * index),
                          )
                          .slideX(
                            begin: -0.3,
                            duration: 400.ms,
                            delay: Duration(milliseconds: 50 * index),
                            curve: Curves.easeOutCubic,
                          );
                    },
                  ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.delete_sweep),
            title: const Text('Clear All Chats'),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Clear All Chats'),
                  content: const Text(
                      'Are you sure you want to delete all chat history?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Clear All'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref
                    .read(chatSessionsProvider.notifier)
                    .deleteAllSessions();
                // Create new session
                final models = ref.read(availableModelsProvider);
                final newSession = await ref
                    .read(chatSessionsProvider.notifier)
                    .createNewSession(
                        model: models.isNotEmpty ? models.first : 'gemma:2b');
                ref.read(currentSessionProvider.notifier).state = newSession;
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}
