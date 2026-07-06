class ChatMessage {
  final String text;
  final bool isUser; // true = sent by user, false = sent by AI
  final DateTime timestamp;
  final bool isEmergency;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.isEmergency = false,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp,
      'isEmergency': isEmergency,
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      text: map['text'] ?? '',
      isUser: map['isUser'] ?? false,
      timestamp: map['timestamp'] != null
          ? (map['timestamp']).toDate()
          : DateTime.now(),
      isEmergency: map['isEmergency'] ?? false,
    );
  }
}
