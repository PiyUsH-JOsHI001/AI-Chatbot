class Message {
  final String role;
  final String text;
  final DateTime timestamp;

  Message({
    required this.role,
    required this.text,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'role': role,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        role: json['role'],
        text: json['text'],
        timestamp: DateTime.parse(json['timestamp']),
      );
}
