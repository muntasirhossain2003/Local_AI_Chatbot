import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';

import '../models/chat_session.dart';

class DatabaseService {
  static Database? _database;
  static final _store = StoreRef<String, Map<String, dynamic>>('chat_sessions');
  static final _configStore = StoreRef<String, Object>('config');

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    if (kIsWeb) {
      return await databaseFactoryWeb.openDatabase('chat_app.db');
    } else {
      final appDir = await getApplicationDocumentsDirectory();
      final dbPath = join(appDir.path, 'chat_app.db');
      return await databaseFactoryIo.openDatabase(dbPath);
    }
  }

  static Future<void> saveChatSession(ChatSession session) async {
    final db = await database;
    await _store.record(session.id).put(db, session.toJson());
  }

  static Future<List<ChatSession>> getAllChatSessions() async {
    try {
      final db = await database;
      final records = await _store.find(db);
      return records
          .map((record) => ChatSession.fromJson(record.value))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (e) {
      debugPrint('Error loading chat sessions: $e');
      return [];
    }
  }

  static Future<ChatSession?> getChatSession(String id) async {
    try {
      final db = await database;
      final record = await _store.record(id).get(db);
      if (record == null) return null;
      return ChatSession.fromJson(record);
    } catch (e) {
      debugPrint('Error loading chat session: $e');
      return null;
    }
  }

  static Future<void> deleteChatSession(String id) async {
    final db = await database;
    await _store.record(id).delete(db);
  }

  static Future<void> deleteAllSessions() async {
    final db = await database;
    await _store.delete(db);
  }

  // Config methods for app settings
  static Future<void> setConfigBool(String key, bool value) async {
    try {
      final db = await database;
      await _configStore.record(key).put(db, value);
    } catch (e) {
      debugPrint('Error setting config: $e');
      rethrow;
    }
  }

  static Future<bool?> getConfigBool(String key) async {
    try {
      final db = await database;
      final value = await _configStore.record(key).get(db);
      if (value is bool) return value;
      return null;
    } catch (e) {
      debugPrint('Error getting config: $e');
      return null;
    }
  }
}
