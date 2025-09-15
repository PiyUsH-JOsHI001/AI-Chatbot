import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _apiKeyKey = 'openai_api_key';
  static const String _useMockModeKey = 'use_mock_mode';

  Future<void> saveApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyKey, apiKey);
  }

  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiKeyKey);
  }

  Future<void> setUseMockMode(bool useMock) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useMockModeKey, useMock);
  }

  Future<bool> getUseMockMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_useMockModeKey) ?? true; // Default to mock mode
  }

  Future<void> clearApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_apiKeyKey);
  }
}
