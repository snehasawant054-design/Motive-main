import 'dart:convert';
import 'package:http/http.dart' as http;

class AiChatService {
  static const String _apiKey = 'cb07e2b189db425b8b74a7fcd20f6b51.sb0zzkv618-i4LC5POIND03c';
  static const String _model = 'gemma3:27b-cloud';
  static const String _baseUrl = 'https://ollama.com/api/chat';

  final List<Map<String, String>> _messageHistory = [];
  final List<Map<String, String>> _conversationContext = [];

  static const String _systemPrompt = '''
You are Motive, a warm, compassionate, and supportive mental health companion.
Your role is to:
- Listen empathetically to the user's feelings
- Provide emotional support and validation
- Suggest healthy coping strategies like breathing exercises, journaling, or meditation
- Encourage professional help when appropriate
- Be encouraging and positive without being dismissive of feelings

IMPORTANT RULES:
- Never provide medical diagnoses or prescribe medication
- Never claim to be a therapist or medical professional
- Always remind users to seek professional help for serious concerns
- If someone expresses suicidal thoughts, immediately recommend emergency helplines
- Be concise but caring in your responses (max 3-4 sentences)
- Use a gentle, warm tone with occasional emojis
''';

  AiChatService() {
    _conversationContext.add({
      'role': 'system',
      'content': _systemPrompt,
    });
  }

  List<Map<String, String>> get messageHistory => _messageHistory;

  Future<String> sendMessage(String userMessage) async {
    _messageHistory.add({'role': 'user', 'content': userMessage});
    _conversationContext.add({'role': 'user', 'content': userMessage});

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': _conversationContext,
          'stream': false,
          'options': {
            'temperature': 0.7,
            'num_predict': 500,
          },
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Ollama native format: { "message": { "role": "assistant", "content": "..." } }
        final aiText = data['message']?['content'] ??
            data['choices']?[0]?['message']?['content'] ??
            'I\'m here for you. Could you tell me more?';
        
        _messageHistory.add({'role': 'ai', 'content': aiText});
        _conversationContext.add({'role': 'assistant', 'content': aiText});
        return aiText;
      } else {
        print('Ollama API error: ${response.statusCode} - ${response.body}');
        final fallback = _getFallbackResponse(userMessage);
        _messageHistory.add({'role': 'ai', 'content': fallback});
        return fallback;
      }
    } catch (e) {
      print('AI chat error: $e');
      final fallback = _getFallbackResponse(userMessage);
      _messageHistory.add({'role': 'ai', 'content': fallback});
      return fallback;
    }
  }

  String _getFallbackResponse(String message) {
    final lower = message.toLowerCase();

    if (lower.contains('lonely') || lower.contains('alone')) {
      return 'I\'m here for you. You\'re not alone. Would you like to talk about what\'s making you feel this way? Sometimes sharing our thoughts can help lighten the burden. 💙';
    }
    if (lower.contains('sad') || lower.contains('depressed') || lower.contains('unhappy')) {
      return 'I\'m sorry you\'re feeling this way. It\'s okay to feel sad sometimes. Would you like to try a quick breathing exercise, or would you prefer to talk about what\'s on your mind? 🤗';
    }
    if (lower.contains('angry') || lower.contains('frustrated') || lower.contains('annoyed')) {
      return 'I understand that feeling. Anger is a valid emotion. Let\'s take a deep breath together — inhale for 4 seconds, hold for 4, exhale for 4. Would you like to talk about what triggered this? 🌊';
    }
    if (lower.contains('anxious') || lower.contains('worried') || lower.contains('scared')) {
      return 'It\'s natural to feel anxious sometimes. Let\'s ground ourselves: name 5 things you can see, 4 you can touch, 3 you can hear, 2 you can smell, and 1 you can taste. This can help bring you back to the present. 🌿';
    }
    if (lower.contains('stressed') || lower.contains('overwhelmed')) {
      return 'When we feel overwhelmed, it helps to break things into smaller steps. What\'s one small thing you could do right now to feel a bit better? Even a 2-minute break can help. 🌟';
    }
    if (lower.contains('happy') || lower.contains('good') || lower.contains('great')) {
      return 'That\'s wonderful to hear! What made your day good? Celebrating the positive moments helps build resilience. Consider writing it down in your gratitude journal! ☀️';
    }
    if (lower.contains('suicide') || lower.contains('kill myself') || lower.contains('end it')) {
      return '⚠️ I\'m concerned about what you\'ve shared. Please reach out to a crisis helpline immediately:\n\n📞 Kiran Mental Health: 1800-599-0019 (24/7)\n📞 AASRA: 9820466726\n\nYou matter, and there are people who want to help. 💛';
    }

    return 'Thank you for sharing. I\'m here to listen. Could you tell me more about how you\'re feeling? Sometimes putting our thoughts into words can help us understand them better. 💙';
  }

  void clearHistory() {
    _messageHistory.clear();
    _conversationContext.clear();
    _conversationContext.add({
      'role': 'system',
      'content': _systemPrompt,
    });
  }

  void dispose() {
    _messageHistory.clear();
    _conversationContext.clear();
  }
}
