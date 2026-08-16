enum MessageRole { user, assistant }

MessageRole roleFromString(String value) =>
    value == 'user' ? MessageRole.user : MessageRole.assistant;

class ChatMessage {
  final String id;
  final MessageRole role;
  final String content;
  final DateTime createdAt;

  final bool isPending;

  final bool isFailed;

  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.isPending = false,
    this.isFailed = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'].toString(),
      role: roleFromString(json['role'] as String),
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  ChatMessage copyWith({bool? isPending, bool? isFailed}) {
    return ChatMessage(
      id: id,
      role: role,
      content: content,
      createdAt: createdAt,
      isPending: isPending ?? this.isPending,
      isFailed: isFailed ?? this.isFailed,
    );
  }
}
