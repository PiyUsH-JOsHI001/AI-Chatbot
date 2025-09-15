import 'message.dart';

class ChatSession {
  final String dateKey;
  final DateTime date;
  final List<Message> messages;
  final String preview;

  ChatSession({
    required this.dateKey,
    required this.date,
    required this.messages,
    required this.preview,
  });

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'date': date.toIso8601String(),
        'messages': messages.map((msg) => msg.toJson()).toList(),
        'preview': preview,
      };

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
        dateKey: json['dateKey'],
        date: DateTime.parse(json['date']),
        messages: (json['messages'] as List)
            .map((msgJson) => Message.fromJson(msgJson))
            .toList(),
        preview: json['preview'],
      );
}
