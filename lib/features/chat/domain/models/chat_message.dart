class ChatMessage {
  final String? id;
  final String role;
  final String text;
  final DateTime timestamp;

  const ChatMessage({
    this.id,
    required this.role,
    required this.text,
    required this.timestamp,
  });

  bool get isUser => role == 'user';

  Map<String, dynamic> toJson() => {
        'role': role,
        'messageText': text,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json, [String? docId]) {
    return ChatMessage(
      id: docId,
      role: json['role'] as String? ?? 'user',
      text: json['messageText'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }
}
