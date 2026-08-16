import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/chat_message.dart';

class ChatService {
  final _api = ApiClient.instance;

  /// GET /chat/history -> { messages: [...] }
  Future<List<ChatMessage>> getHistory() async {
    final res = await _api.get(ApiConstants.chatHistory);
    final list = res['messages'] as List<dynamic>? ?? [];
    return list
        .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  /// POST /chat/message -> { userMessage, assistantMessage }
  /// بيرجّع الرسالتين (رسالة المستخدم + رد المساعد) بنفس الطلب
  Future<(ChatMessage user, ChatMessage assistant)> sendMessage(
    String content,
  ) async {
    final res = await _api.post(ApiConstants.chatMessage, data: {
      'content': content,
    });
    final userMsg = ChatMessage(
      id: res['userMessage']['id'].toString(),
      role: MessageRole.user,
      content: res['userMessage']['content'] as String,
      createdAt: DateTime.parse(res['userMessage']['created_at'] as String),
    );
    final assistantMsg = ChatMessage(
      id: res['assistantMessage']['id'].toString(),
      role: MessageRole.assistant,
      content: res['assistantMessage']['content'] as String,
      createdAt:
          DateTime.parse(res['assistantMessage']['created_at'] as String),
    );
    return (userMsg, assistantMsg);
  }
}
