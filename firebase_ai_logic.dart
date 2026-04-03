import 'dart:convert';
import 'package:http/http.dart' as http;

class FirebaseAILogic {
  static const String _geminiApiKey = 'Your API key';

  static Future<Map<String, dynamic>?> generateSuggestions(String prompt) async {
    final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_geminiApiKey');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [{"text": prompt}]
            }
          ],
          "generationConfig": {
            "responseMimeType": "application/json"
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String textResponse = data['candidates'][0]['content']['parts'][0]['text'];
        return jsonDecode(textResponse);
      } else {
        print('LLM API error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Text generation error: $e');
      return null;
    }
  }
}