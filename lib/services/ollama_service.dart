import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/message.dart';

class OllamaService {
  static const String baseUrl = 'http://localhost:11434';

  static Future<List<String>> getAvailableModels() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/tags'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final models =
            (data['models'] as List).map((m) => m['name'] as String).toList();
        return models;
      }
      return ['gemma:2b'];
    } catch (e) {
      return ['gemma:2b'];
    }
  }

  static Stream<String> sendMessage({
    required String message,
    required String model,
    required List<Message> conversationHistory,
    String? systemPrompt,
  }) async* {
    try {
      final messages = [
        if (systemPrompt != null && systemPrompt.isNotEmpty)
          {'role': 'system', 'content': systemPrompt},
        ...conversationHistory.map((msg) => {
              'role': msg.isUser ? 'user' : 'assistant',
              'content': msg.content,
            }),
        {'role': 'user', 'content': message},
      ];

      final request = http.Request('POST', Uri.parse('$baseUrl/api/chat'));
      request.headers['Content-Type'] = 'application/json';
      request.body = json.encode({
        'model': model,
        'messages': messages,
        'stream': true,
      });

      final streamedResponse = await request.send();

      await for (var chunk in streamedResponse.stream.transform(utf8.decoder)) {
        final lines = chunk.split('\n').where((line) => line.trim().isNotEmpty);
        for (var line in lines) {
          try {
            final data = json.decode(line);
            if (data['message']?['content'] != null) {
              yield data['message']['content'] as String;
            }
          } catch (_) {}
        }
      }
    } catch (e) {
      yield 'Error: Unable to connect to Ollama. Please make sure Ollama is running.';
    }
  }
}
