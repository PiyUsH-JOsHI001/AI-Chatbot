import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/message.dart';
import '../models/chat_session.dart';

class ChatHistoryService {
  static const String _chatSessionsKey = 'chat_sessions';

  // Generate date key for grouping messages by date
  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Save current chat messages grouped by date
  Future<void> saveChat(List<Message> messages) async {
    if (messages.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final dateKey = _getDateKey(messages.last.timestamp);
    final date = DateTime(messages.last.timestamp.year, messages.last.timestamp.month, messages.last.timestamp.day);
    
    // Get existing sessions
    final sessionsJson = prefs.getString(_chatSessionsKey);
    List<ChatSession> sessions = [];
    
    if (sessionsJson != null) {
      final List<dynamic> decoded = jsonDecode(sessionsJson);
      sessions = decoded.map((json) => ChatSession.fromJson(json)).toList();
    }

    // Find existing session for this date
    final existingIndex = sessions.indexWhere((session) => session.dateKey == dateKey);
    
    // Create preview from last message
    final preview = messages.isNotEmpty 
        ? (messages.last.text.length > 30 
            ? '${messages.last.text.substring(0, 30)}...' 
            : messages.last.text)
        : 'No messages';

    if (existingIndex >= 0) {
      // Update existing session
      sessions[existingIndex] = ChatSession(
        dateKey: dateKey,
        date: date,
        messages: messages,
        preview: preview,
      );
    } else {
      // Add new session
      sessions.add(ChatSession(
        dateKey: dateKey,
        date: date,
        messages: messages,
        preview: preview,
      ));
    }

    // Sort sessions by date (newest first)
    sessions.sort((a, b) => b.date.compareTo(a.date));
    
    // Save updated sessions
    final sessionsJsonEncoded = sessions.map((session) => session.toJson()).toList();
    await prefs.setString(_chatSessionsKey, jsonEncode(sessionsJsonEncoded));
  }

  // Load all chat sessions
  Future<List<ChatSession>> loadChatSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = prefs.getString(_chatSessionsKey);
    
    if (sessionsJson == null) return [];
    
    final List<dynamic> decoded = jsonDecode(sessionsJson);
    final sessions = decoded.map((json) => ChatSession.fromJson(json)).toList();
    
    // Sort by date (newest first)
    sessions.sort((a, b) => b.date.compareTo(a.date));
    
    return sessions;
  }

  // Load specific chat by date key
  Future<List<Message>> loadChatByDate(String dateKey) async {
    final sessions = await loadChatSessions();
    final session = sessions.firstWhere(
      (session) => session.dateKey == dateKey,
      orElse: () => ChatSession(dateKey: dateKey, date: DateTime.now(), messages: [], preview: ''),
    );
    return session.messages;
  }

  // Clear all chat history
  Future<void> clearChat() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chatSessionsKey);
  }

  // Clear specific date chat
  Future<void> clearChatByDate(String dateKey) async {
    final prefs = await SharedPreferences.getInstance();
    final sessionsJson = prefs.getString(_chatSessionsKey);
    
    if (sessionsJson == null) return;
    
    List<ChatSession> sessions = [];
    final List<dynamic> decoded = jsonDecode(sessionsJson);
    sessions = decoded.map((json) => ChatSession.fromJson(json)).toList();
    
    sessions.removeWhere((session) => session.dateKey == dateKey);
    
    final sessionsJsonEncoded = sessions.map((session) => session.toJson()).toList();
    await prefs.setString(_chatSessionsKey, jsonEncode(sessionsJsonEncoded));
  }

  String formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    if (messageDate == today) {
      return 'Today';
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  String formatDateForDisplay(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    
    if (date == today) {
      return 'Today';
    } else if (date == yesterday) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
