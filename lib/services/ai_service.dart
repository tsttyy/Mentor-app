// lib/services/ai_service.dart
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

/// Simple AI service using OpenAI / compatible API.
/// Adjust baseUrl/model according to the provider you use.
class AIService {
  AIService._();
  static final AIService instance = AIService._();

  final String _baseUrl = 'https://api.openai.com/v1/chat/completions';
  String get _apiKey => dotenv.env['OPENAI_API_KEY'] ?? '';

  Future<String> ask({
    required String prompt,
    String systemPrompt = 'You are a friendly study mentor.',
  }) async {
    if (_apiKey.isEmpty) {
      return 'API key missing. Please configure OPENAI_API_KEY in .env';
    }

    try {
      final res = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini', // or any chat model
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': prompt},
          ],
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final msg = data['choices'][0]['message']['content'] as String;
        return msg.trim();
      }
      return 'Error: ${res.statusCode} ${res.body}';
    } catch (e) {
      return 'Request failed: $e';
    }
  }
}
