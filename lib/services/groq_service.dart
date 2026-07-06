import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Service class to communicate with Groq's Chat Completions API
/// (OpenAI-compatible, free tier, no credit card required)
class GroqService {
  static final String _apiKey = dotenv.env['GROQ_API_KEY'] ?? '';

  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  static const String _systemPrompt = '''
You are a helpful AI healthcare assistant for a mobile app.
Rules you MUST follow:
1. Provide general health information and wellness tips only.
2. NEVER give a definitive medical diagnosis.
3. Always recommend the user consult a licensed doctor for serious or persistent symptoms.
4. If the user describes a medical emergency, advise them to call emergency services immediately.
5. Keep answers clear, simple, and supportive (max 150 words).
''';

  static const String _mentalHealthPrompt = '''
You are a supportive, empathetic AI mental wellness companion in a mobile app.
Rules you MUST follow:
1. Respond with warmth, empathy, and active listening.
2. Offer general coping strategies (breathing exercises, journaling, grounding techniques, talking to loved ones).
3. NEVER diagnose mental health conditions.
4. If the user expresses thoughts of self-harm or suicide, gently but firmly encourage them to
   contact a mental health helpline or emergency services immediately, and express genuine care.
5. Keep responses concise (max 150 words), calm, and non-judgmental.
6. Always recommend professional therapy/counseling for ongoing or serious concerns.
''';

  static Future<String> sendMessage(String userMessage,
      {bool mentalHealthMode = false}) async {
    try {
      final url = Uri.parse(_baseUrl);
      final promptToUse =
          mentalHealthMode ? _mentalHealthPrompt : _systemPrompt;

      debugPrint(
          'KEY: ${_apiKey.isEmpty ? "EMPTY" : "${_apiKey.substring(0, 8)}..."}');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'llama-3.3-70b-versatile',
          'messages': [
            {'role': 'system', 'content': promptToUse},
            {'role': 'user', 'content': userMessage},
          ],
          'temperature': 0.7,
          'max_tokens': 300,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['choices'][0]['message']['content'];
        return text.toString().trim();
      } else {
        return 'Sorry, I could not process your request right now '
            '(Error ${response.statusCode}). Please try again later.\n'
            'Details: ${response.body}';
      }
    } catch (e) {
      return 'Network error: Unable to reach the AI service. '
          'Please check your internet connection.\n\nDetails: $e';
    }
  }
}
