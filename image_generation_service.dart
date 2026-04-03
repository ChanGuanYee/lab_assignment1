import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ImageGenerationService {
  static const String _hfToken = 'Your API key';
  static Future<Uint8List?> generateImage(String prompt) async {
    const apiUrl = 'https://router.huggingface.co/hf-inference/models/stabilityai/stable-diffusion-xl-base-1.0';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $_hfToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({"inputs": prompt}),
      );

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        print('Hugging Face API error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Image generation error: $e');
      return null;
    }
  }
}