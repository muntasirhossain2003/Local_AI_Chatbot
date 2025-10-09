import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart' as sembast_web;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Local AI Chat',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const SplashScreenWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Splash Screen Widget
class SplashScreenWrapper extends StatefulWidget {
  const SplashScreenWrapper({super.key});

  @override
  State<SplashScreenWrapper> createState() => _SplashScreenWrapperState();
}

class _SplashScreenWrapperState extends State<SplashScreenWrapper> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 3));
    try {
      final db = ChatDatabase();
      final seen = await db.getConfigBool('seenOnboarding') ?? false;
      if (!mounted) return;
      if (!seen) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const OnboardingScreen()),
        );
        return;
      }
    } catch (e) {
      // ignore and fallback to home
      debugPrint('Error reading onboarding flag: $e');
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ChatHomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(75),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(75),
                child: Image.asset(
                  'assets/images/ai_chatbot_logo.jpeg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.chat_bubble_outline,
                      size: 80,
                      color: Colors.blue,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'AI Chat Assistant',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Powered by Ollama',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

// Onboarding Screen
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _index = 0;
  Timer? _autoTimer;

  final List<String> _images = [
    'assets/onBoardScreen Image/onLoading1.png',
    'assets/onBoardScreen Image/onLoading2.png',
    'assets/onBoardScreen Image/onLoading3.png',
  ];

  void _next() {
    if (_index < _images.length - 1) {
      setState(() {
        _index++;
      });
    }
  }

  void _getStarted() async {
    final db = ChatDatabase();
    await db.setConfigBool('seenOnboarding', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const ChatHomeScreen()),
    );
  }

  @override
  void initState() {
    super.initState();

    // Auto advance every 2.5 seconds
    _autoTimer = Timer.periodic(const Duration(milliseconds: 2500), (timer) {
      if (!mounted) return;
      if (_index >= _images.length - 1) {
        timer.cancel();
        return;
      }
      setState(() {
        _index++;
      });
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Image.asset(
                        _images[_index],
                        fit: BoxFit.contain,
                        errorBuilder: (c, e, st) => const Icon(
                          Icons.image,
                          size: 120,
                          color: Colors.grey,
                        ),
                      )
                          .animate(key: ValueKey(_index))
                          .fadeIn(duration: 800.ms)
                          .scale(begin: const Offset(0.8, 0.8)),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _index == 0
                          ? 'Welcome to AI Chat Assistant'
                          : _index == 1
                              ? 'Powered by Local AI Models'
                              : 'Let\'s Get Started!',
                      textAlign: TextAlign.center,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    )
                        .animate(key: ValueKey('title_$_index'))
                        .fadeIn(duration: 600.ms)
                        .slideY(begin: 0.3),
                    const SizedBox(height: 8),
                    Text(
                      _index == 0
                          ? 'Your intelligent conversation partner'
                          : _index == 1
                              ? 'Fast, secure, and private'
                              : 'Start chatting with AI now',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    )
                        .animate(key: ValueKey('subtitle_$_index'))
                        .fadeIn(duration: 600.ms, delay: 200.ms)
                        .slideY(begin: 0.3),
                  ],
                ),
              )
                  .animate(key: ValueKey('content_$_index'))
                  .fadeIn(duration: 1000.ms),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: [
                  Row(
                    children: List.generate(
                      _images.length,
                      (i) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _index == i ? 18 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _index == i ? Colors.blue : Colors.grey[400],
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ).animate(key: ValueKey('dot_$i')).scale(
                          begin: const Offset(0.5, 0.5), duration: 300.ms),
                    ),
                  ),
                  const Spacer(),
                  if (_index < _images.length - 1)
                    ElevatedButton(
                      onPressed: _next,
                      child: const Text('Next'),
                    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.5)
                  else
                    ElevatedButton(
                      onPressed: _getStarted,
                      child: const Text('Get Started'),
                    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.5),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

// Chat History Model
class ChatSession {
  String id;
  String title;
  List<Message> messages;
  DateTime createdAt;
  DateTime lastUpdated;

  ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    required this.lastUpdated,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'messages': messages.map((m) => m.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'] as String,
      title: json['title'] as String,
      messages: (json['messages'] as List)
          .map((m) => Message.fromJson(m as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );
  }
}

// Sembast Database Service
class ChatDatabase {
  static final ChatDatabase _instance = ChatDatabase._internal();
  factory ChatDatabase() => _instance;
  ChatDatabase._internal();

  static Database? _database;
  static bool _isInitializing = false;
  final _store = StoreRef<String, Map<String, dynamic>>('chat_sessions');

  Future<Database> get database async {
    // If database exists and is not closed, return it
    if (_database != null) {
      try {
        // Test if database is still valid by attempting a simple query
        await _store.find(_database!);
        return _database!;
      } catch (e) {
        debugPrint('Database validation failed, reinitializing: $e');
        _database = null;
      }
    }

    // Prevent multiple simultaneous initializations
    if (_isInitializing) {
      debugPrint('Database initialization already in progress, waiting...');
      while (_isInitializing) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
      if (_database != null) return _database!;
    }

    _isInitializing = true;
    try {
      _database = await _initDatabase();
      return _database!;
    } finally {
      _isInitializing = false;
    }
  }

  Future<Database> _initDatabase() async {
    try {
      if (kIsWeb) {
        // For web platform, use sembast_web
        debugPrint('Initializing web database...');
        final db = await sembast_web.databaseFactoryWeb
            .openDatabase('chat_database.db');
        debugPrint('Web database initialized successfully');
        return db;
      } else {
        // For mobile/desktop platforms, use sembast with path_provider
        debugPrint('Initializing mobile/desktop database...');
        final appDir = await getApplicationDocumentsDirectory();
        final dbPath = path.join(appDir.path, 'chat_database.db');
        debugPrint('Database path: $dbPath');

        // Use sembast_io databaseFactory for mobile/desktop
        final db = await databaseFactoryIo.openDatabase(dbPath);
        debugPrint('Mobile/desktop database initialized successfully');
        return db;
      }
    } catch (e, stackTrace) {
      debugPrint('Error initializing database: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }

  // Save a chat session
  Future<void> saveChatSession(ChatSession session) async {
    try {
      final db = await database;
      await _store.record(session.id).put(db, session.toJson());
      debugPrint('Chat session saved: ${session.id}');
    } catch (e) {
      debugPrint('Error saving chat session: $e');
      rethrow;
    }
  }

  // Get all chat sessions
  Future<List<ChatSession>> getAllChatSessions() async {
    try {
      final db = await database;
      final snapshots = await _store.find(db);

      final sessions = snapshots
          .map((snapshot) {
            try {
              return ChatSession.fromJson(snapshot.value);
            } catch (e) {
              debugPrint('Error parsing chat session: $e');
              return null;
            }
          })
          .whereType<ChatSession>()
          .toList();

      // Sort by last updated date (newest first)
      sessions.sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));

      debugPrint('Loaded ${sessions.length} chat sessions');
      return sessions;
    } catch (e) {
      debugPrint('Error getting all chat sessions: $e');
      return [];
    }
  }

  // Get a specific chat session
  Future<ChatSession?> getChatSession(String id) async {
    try {
      final db = await database;
      final snapshot = await _store.record(id).get(db);

      if (snapshot != null) {
        return ChatSession.fromJson(snapshot);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting chat session $id: $e');
      return null;
    }
  }

  // Delete a chat session
  Future<void> deleteChatSession(String id) async {
    try {
      final db = await database;
      await _store.record(id).delete(db);
      debugPrint('Chat session deleted: $id');
    } catch (e) {
      debugPrint('Error deleting chat session: $e');
      rethrow;
    }
  }

  // Delete all chat sessions
  Future<void> deleteAllChatSessions() async {
    try {
      final db = await database;
      await _store.delete(db);
      debugPrint('All chat sessions deleted');
    } catch (e) {
      debugPrint('Error deleting all chat sessions: $e');
      rethrow;
    }
  }

  // Update a chat session
  Future<void> updateChatSession(ChatSession session) async {
    await saveChatSession(session); // Same as save, will overwrite
  }

  // Config store for app flags like onboarding
  final _configStore = StoreRef<String, Object>('config');

  Future<void> setConfigBool(String key, bool value) async {
    try {
      final db = await database;
      await _configStore.record(key).put(db, value);
      debugPrint('Config saved: $key = $value');
    } catch (e) {
      debugPrint('Error setting config bool: $e');
      rethrow;
    }
  }

  Future<bool?> getConfigBool(String key) async {
    try {
      final db = await database;
      final value = await _configStore.record(key).get(db);
      if (value == null) return null;
      if (value is bool) return value;
      // If stored as string for some reason
      if (value is String) return value.toLowerCase() == 'true';
      return null;
    } catch (e) {
      debugPrint('Error getting config bool: $e');
      return null;
    }
  }

  // Clear the database (useful for testing or reset)
  Future<void> clearDatabase() async {
    try {
      _database = null;
      debugPrint('Database reference cleared');
    } catch (e) {
      debugPrint('Error clearing database: $e');
    }
  }

  // Check if database is healthy and accessible
  Future<bool> isDatabaseHealthy() async {
    try {
      final db = await database;
      // Try a simple read operation
      await _configStore.record('health_check').get(db);
      return true;
    } catch (e) {
      debugPrint('Database health check failed: $e');
      return false;
    }
  }

  // Initialize database with retry logic
  Future<void> ensureInitialized() async {
    int retries = 3;
    while (retries > 0) {
      try {
        await database;
        debugPrint('Database initialized successfully');
        return;
      } catch (e) {
        retries--;
        debugPrint('Database initialization failed, retries left: $retries');
        if (retries > 0) {
          await Future.delayed(Duration(milliseconds: 500));
          _database = null; // Clear the failed database reference
        } else {
          rethrow;
        }
      }
    }
  }
}

class Message {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  Message({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      text: json['text'] as String,
      isUser: json['isUser'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

// Main Chat Home Screen with Drawer
class ChatHomeScreen extends StatefulWidget {
  const ChatHomeScreen({super.key});

  @override
  State<ChatHomeScreen> createState() => _ChatHomeScreenState();
}

class _ChatHomeScreenState extends State<ChatHomeScreen> {
  List<ChatSession> _chatHistory = [];
  ChatSession? _currentSession;
  final ChatDatabase _database = ChatDatabase();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChatHistory();
  }

  Future<void> _loadChatHistory() async {
    setState(() => _isLoading = true);

    try {
      final sessions = await _database.getAllChatSessions();

      setState(() {
        _chatHistory = sessions;
        if (_chatHistory.isNotEmpty) {
          _currentSession = _chatHistory.first;
        } else {
          _createNewChat();
        }
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading chat history: $e');
      setState(() => _isLoading = false);
      _createNewChat();
    }
  }

  Future<void> _createNewChat() async {
    final newSession = ChatSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'New Chat ${_chatHistory.length + 1}',
      messages: [],
      createdAt: DateTime.now(),
      lastUpdated: DateTime.now(),
    );

    try {
      await _database.saveChatSession(newSession);

      setState(() {
        _chatHistory.insert(0, newSession);
        _currentSession = newSession;
      });
    } catch (e) {
      debugPrint('Error creating new chat: $e');
    }
  }

  void _loadChat(ChatSession session) {
    setState(() {
      _currentSession = session;
    });
    Navigator.pop(context); // Close drawer
  }

  Future<void> _deleteChat(ChatSession session) async {
    try {
      await _database.deleteChatSession(session.id);

      setState(() {
        _chatHistory.remove(session);
        if (_currentSession?.id == session.id) {
          if (_chatHistory.isNotEmpty) {
            _currentSession = _chatHistory.first;
          } else {
            _createNewChat();
          }
        }
      });
    } catch (e) {
      debugPrint('Error deleting chat: $e');
    }
  }

  Future<void> _updateCurrentSession(List<Message> messages) async {
    if (_currentSession != null) {
      setState(() {
        _currentSession!.messages = messages;
        _currentSession!.lastUpdated = DateTime.now();

        // Update title based on first user message
        if (messages.isNotEmpty && messages.first.isUser) {
          final firstMessage = messages.first.text;
          _currentSession!.title = firstMessage.length > 30
              ? '${firstMessage.substring(0, 30)}...'
              : firstMessage;
        }
      });

      // Save to database
      try {
        await _database.updateChatSession(_currentSession!);
      } catch (e) {
        debugPrint('Error updating chat session: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentSession?.title ?? 'AI Chat'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue, Colors.lightBlueAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 60,
                    color: Colors.white,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'AI Chat Assistant',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add, color: Colors.blue),
              title: const Text(
                'New Chat',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: () {
                _createNewChat();
                Navigator.pop(context);
              },
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.history, size: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    'Previous Chats',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _chatHistory.isEmpty
                  ? Center(
                      child: Text(
                        'No previous chats',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _chatHistory.length,
                      itemBuilder: (context, index) {
                        final chat = _chatHistory[index];
                        final isActive = _currentSession?.id == chat.id;
                        return ListTile(
                          leading: Icon(
                            Icons.chat,
                            color: isActive ? Colors.blue : Colors.grey,
                          ),
                          title: Text(
                            chat.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: isActive
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isActive ? Colors.blue : Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            '${chat.messages.length} messages • ${_formatDate(chat.lastUpdated)}',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[600]),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Chat'),
                                  content: const Text(
                                      'Are you sure you want to delete this chat?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        _deleteChat(chat);
                                        Navigator.pop(context);
                                      },
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          selected: isActive,
                          selectedTileColor: Colors.blue.withValues(alpha: 0.1),
                          onTap: () => _loadChat(chat),
                        )
                            .animate()
                            .fadeIn(
                              delay: Duration(milliseconds: 50 * index),
                              duration: const Duration(milliseconds: 400),
                            )
                            .slideX(
                              begin: -0.2,
                              end: 0,
                              delay: Duration(milliseconds: 50 * index),
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOutCubic,
                            );
                      },
                    ),
            ),
          ],
        ),
      ),
      body: _currentSession == null
          ? const Center(child: CircularProgressIndicator())
          : ChatScreen(
              key: ValueKey(_currentSession!.id),
              initialMessages: _currentSession!.messages,
              onMessagesChanged: _updateCurrentSession,
            ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return 'Today';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

class ChatScreen extends StatefulWidget {
  final List<Message> initialMessages;
  final Function(List<Message>) onMessagesChanged;

  const ChatScreen({
    super.key,
    required this.initialMessages,
    required this.onMessagesChanged,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<Message> _messages;

  final String _baseUrl = 'http://localhost:11434';
  bool _isLoading = false;
  bool _isStreaming = false;
  String _selectedModel = 'gemma:2b';
  List<String> _availableModels = ['gemma:2b'];
  String _currentStreamingMessage = '';

  @override
  void initState() {
    super.initState();
    _messages = List.from(widget.initialMessages);
    _loadAvailableModels();
  }

  Future<void> _loadAvailableModels() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/tags'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _availableModels =
              (data['models'] as List).map((m) => m['name'] as String).toList();
          if (_availableModels.isNotEmpty) {
            _selectedModel = _availableModels[0];
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading models: $e');
      _showError('Could not connect to Ollama. Make sure it\'s running!');
    }
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(Message(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isLoading = true;
      _isStreaming = true;
      _currentStreamingMessage = '';
    });
    widget.onMessagesChanged(_messages);

    _controller.clear();
    _scrollToBottom();

    try {
      // Add placeholder for AI response
      setState(() {
        _messages.add(Message(
          text: '',
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
      widget.onMessagesChanged(_messages);

      final request = http.Request(
        'POST',
        Uri.parse('$_baseUrl/api/generate'),
      );

      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode({
        'model': _selectedModel,
        'prompt': text,
        'stream': true,
      });

      final streamedResponse = await request.send();

      await for (var chunk in streamedResponse.stream.transform(utf8.decoder)) {
        final lines = chunk.split('\n').where((line) => line.trim().isNotEmpty);

        for (var line in lines) {
          try {
            final json = jsonDecode(line);

            if (json['response'] != null) {
              setState(() {
                _currentStreamingMessage += json['response'] as String;
                if (_messages.isNotEmpty && !_messages.last.isUser) {
                  _messages[_messages.length - 1] = Message(
                    text: _currentStreamingMessage,
                    isUser: false,
                    timestamp: DateTime.now(),
                  );
                }
              });
              widget.onMessagesChanged(_messages);
              _scrollToBottom();
            }

            if (json['done'] == true) {
              setState(() {
                _isLoading = false;
                _isStreaming = false;
                _currentStreamingMessage = '';
              });
              widget.onMessagesChanged(_messages);
              break;
            }
          } catch (e) {
            debugPrint('Error parsing chunk: $e');
          }
        }
      }
    } catch (e) {
      setState(() {
        if (_messages.isNotEmpty &&
            !_messages.last.isUser &&
            _messages.last.text.isEmpty) {
          _messages.removeLast();
        }
        _isLoading = false;
        _isStreaming = false;
      });
      widget.onMessagesChanged(_messages);
      _showError('Error: $e\n\nMake sure Ollama is running!');
    }
  }

  void _showError(String message) {
    setState(() {
      _messages.add(Message(
        text: message,
        isUser: false,
        timestamp: DateTime.now(),
      ));
      _isLoading = false;
      _isStreaming = false;
    });
    widget.onMessagesChanged(_messages);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Toolbar for model selection
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
          ),
          child: Row(
            children: [
              const Text('Model: ',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Expanded(
                child: DropdownButton<String>(
                  value: _availableModels.contains(_selectedModel)
                      ? _selectedModel
                      : (_availableModels.isNotEmpty
                          ? _availableModels[0]
                          : 'gemma:2b'),
                  isExpanded: true,
                  items: _availableModels.map((String model) {
                    return DropdownMenuItem<String>(
                      value: model,
                      child: Text(model),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedModel = newValue;
                      });
                    }
                  },
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, size: 20),
                onPressed: _loadAvailableModels,
                tooltip: 'Refresh models',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Clear Chat'),
                      content: const Text(
                          'Are you sure you want to clear all messages in this chat?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _messages.clear();
                            });
                            widget.onMessagesChanged(_messages);
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Clear',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                tooltip: 'Clear chat',
              ),
            ],
          ),
        ),
        Expanded(
          child: _messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Start a conversation with $_selectedModel',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Responses will stream in real-time',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    return MessageBubble(
                      message: message,
                      isStreaming: _isStreaming &&
                          index == _messages.length - 1 &&
                          !message.isUser,
                    )
                        .animate(key: ValueKey('message_$index'))
                        .fadeIn(
                          duration: 400.ms,
                          delay: (index * 100).ms,
                        )
                        .slideY(
                          begin: 0.2,
                          duration: 400.ms,
                          delay: (index * 100).ms,
                          curve: Curves.easeOut,
                        );
                  },
                ),
        ),
        if (_isLoading)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Text(
                  _isStreaming ? 'Streaming...' : 'Thinking...',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.2),
                spreadRadius: 1,
                blurRadius: 5,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                  onSubmitted: _sendMessage,
                  enabled: !_isLoading,
                  maxLines: null,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed:
                    _isLoading ? null : () => _sendMessage(_controller.text),
                color: Colors.blue,
                iconSize: 28,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isStreaming;

  const MessageBubble({
    super.key,
    required this.message,
    this.isStreaming = false,
  });

  // Convert markdown-style formatting to plain text with better formatting
  String _formatText(String text) {
    if (text.isEmpty) return text;

    // Remove markdown code blocks first (```code```)
    text = text.replaceAllMapped(
      RegExp(r'```[\s\S]*?```'),
      (match) => '\n[Code Block]\n',
    );

    // Remove inline code (`code`)
    text = text.replaceAllMapped(
      RegExp(r'`([^`]+)`'),
      (match) => match.group(1) ?? '',
    );

    // Remove markdown bold (**text** or __text__)
    text = text.replaceAllMapped(
      RegExp(r'\*\*([^*]+)\*\*'),
      (match) => match.group(1) ?? '',
    );
    text = text.replaceAllMapped(
      RegExp(r'__([^_]+)__'),
      (match) => match.group(1) ?? '',
    );

    // Remove markdown italic - be careful with single * and _
    text = text.replaceAllMapped(
      RegExp(r'(?<!\*)\*([^*\n]+)\*(?!\*)'),
      (match) => match.group(1) ?? '',
    );

    // Remove markdown headers (# Header)
    text = text.replaceAll(RegExp(r'^#{1,6}\s+', multiLine: true), '');

    // Remove markdown links [text](url)
    text = text.replaceAllMapped(
      RegExp(r'\[([^\]]+)\]\([^)]+\)'),
      (match) => match.group(1) ?? '',
    );

    // Clean up any remaining asterisks used for bullet points
    text = text.replaceAll(RegExp(r'^\s*[\*\-]\s+', multiLine: true), '  • ');

    return text;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            CircleAvatar(
              backgroundColor: Colors.blue[100],
              child: const Icon(Icons.smart_toy, color: Colors.blue),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isUser ? Colors.blue : Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: SelectableText(
                      message.text.isEmpty && isStreaming
                          ? '...'
                          : _formatText(message.text),
                      style: TextStyle(
                        color: message.isUser ? Colors.white : Colors.black87,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                  ),
                  if (isStreaming && !message.isUser) ...[
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.grey[600]!,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: Colors.green[100],
              child: const Icon(Icons.person, color: Colors.green),
            ),
          ],
        ],
      ),
    );
  }
}
