enum MessageSender { user, ai, system }

class ChatMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final List<String>? sourcesUsed;
  final bool isWebSearchUsed;

  ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    this.sourcesUsed,
    this.isWebSearchUsed = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'sender': sender.toString(),
    'timestamp': timestamp.toIso8601String(),
    'sourcesUsed': sourcesUsed,
    'isWebSearchUsed': isWebSearchUsed,
  };
}
