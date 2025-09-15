import 'package:dio/dio.dart';
import 'settings_service.dart';

class AIService {
  final Dio _dio = Dio();
  final SettingsService _settingsService = SettingsService();

  Future<String> getResponse(String userMessage) async {
    final apiKey = await _settingsService.getApiKey();
    final useMockMode = await _settingsService.getUseMockMode();

    if (useMockMode || apiKey == null || apiKey.isEmpty) {
      // Mock mode - simple demo responses
      return _getMockResponse(userMessage);
    }

    // Real AI mode - use provided API key
    try {
      final response = await _dio.post(
        'https://api.openai.com/v1/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'model': 'gpt-3.5-turbo',
          'messages': [
            {'role': 'user', 'content': userMessage},
          ],
        },
      );

      return response.data['choices'][0]['message']['content'];
    } catch (e) {
      return 'Error: Unable to get response from AI. Please check your API key.';
    }
  }

  String _getMockResponse(String userMessage) {
    // Mock responses for testing
    final responses = {
      'hello': 'Hello! This is a mock response for testing.',
      'hi': 'Hi there! This is a mock response.',
      'how are you': 'I\'m doing great! This is just a mock response.',
      'bye': 'Goodbye! This was a mock response.',
      'thank you': 'You\'re welcome! This is a mock response.',
    };

    final lowerMessage = userMessage.toLowerCase();
    for (final key in responses.keys) {
      if (lowerMessage.contains(key)) {
        return responses[key]!;
      }
    }
    return 'This is a mock response for: $userMessage';
  }
}
