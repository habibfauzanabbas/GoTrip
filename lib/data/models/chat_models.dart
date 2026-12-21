// GoTrip - lib/data/models/chat_models.dart

class ChatSession {
  final String sessionId;
  final String userId;
  final String? title;
  final String? lastMessage;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ChatSession({
    required this.sessionId,
    required this.userId,
    this.title,
    this.lastMessage,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      sessionId: json['sessionId'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      title: json['title'] as String?,
      lastMessage: json['lastMessage'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sessionId': sessionId,
      'userId': userId,
      'title': title,
      'lastMessage': lastMessage,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class ChatMessage {
  final String messageId;
  final String sessionId;
  final String sender; // 'user' or 'assistant'
  final String message;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata; // trip cards, action buttons, etc.

  const ChatMessage({
    required this.messageId,
    required this.sessionId,
    required this.sender,
    required this.message,
    required this.createdAt,
    this.metadata,
  });

  bool get isUser => sender == 'user';
  bool get isAssistant => sender == 'assistant';
  bool get hasActions => metadata != null && metadata!.containsKey('actions');
  bool get hasTripCard => metadata != null && metadata!.containsKey('tripCard');

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      messageId: json['messageId'] as String? ?? '',
      sessionId: json['sessionId'] as String? ?? '',
      sender: json['sender'] as String? ?? 'assistant',
      message: json['message'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      'sessionId': sessionId,
      'sender': sender,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'metadata': metadata,
    };
  }
}
