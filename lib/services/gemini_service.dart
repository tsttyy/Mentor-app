import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  final String apiUrl =
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent";

  Future<String> getReply(String query) async {
    try {
      final response = await http.post(
        Uri.parse("$apiUrl?key=${dotenv.env['GEMINI_API_KEY']}"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": query},
              ],
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["candidates"][0]["content"]["parts"][0]["text"];
      } else {
        return "⚠️ Error: ${response.statusCode} ${response.body}";
      }
    } catch (e) {
      return "❌ Failed to connect to Gemini: $e";
    }
  }
}
