import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../models/chat_message.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  List<ChatMessage> messages = [];
  bool isLoadingHistory = false;

  bool isAssistantTyping = false;

  String? errorMessage;

  Future<void> loadHistory() async {
    isLoadingHistory = true;
    notifyListeners();
    try {
      messages = await _chatService.getHistory();
    } on ApiException catch (e) {
      errorMessage = e.message;
    } finally {
      isLoadingHistory = false;
      notifyListeners();
    }
  }

  /// إرسال رسالة جديدة - تظهر فورًا بالواجهة (optimistic) قبل ما يوصل رد السيرفر
  Future<void> send(String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || isAssistantTyping) return;

    errorMessage = null;

    // 1) نضيف رسالة المستخدم فورًا بمعرّف مؤقت، عشان تبين بالواجهة لحظيًا
    final tempId = 'temp-${DateTime.now().microsecondsSinceEpoch}';
    final optimisticMsg = ChatMessage(
      id: tempId,
      role: MessageRole.user,
      content: trimmed,
      createdAt: DateTime.now(),
      isPending: true,
    );
    messages = [...messages, optimisticMsg];
    isAssistantTyping = true;
    notifyListeners();

    // 2) نرسل فعليًا للسيرفر
    try {
      final (userMsg, assistantMsg) = await _chatService.sendMessage(trimmed);
      // نستبدل الرسالة المؤقتة بالرسالة الحقيقية (بمعرّف السيرفر) ونضيف رد المساعد
      messages = [
        for (final m in messages)
          if (m.id == tempId) userMsg else m,
        assistantMsg,
      ];
    } on ApiException catch (e) {
      // نعلّم الرسالة كفاشلة بدل ما نحذفها، عشان المستخدم يقدر يعيد المحاولة
      messages = [
        for (final m in messages)
          if (m.id == tempId)
            m.copyWith(isPending: false, isFailed: true)
          else
            m,
      ];
      errorMessage = e.message;
    } finally {
      isAssistantTyping = false;
      notifyListeners();
    }
  }

  Future<void> retry(ChatMessage failedMessage) async {
    messages = messages.where((m) => m.id != failedMessage.id).toList();
    notifyListeners();
    await send(failedMessage.content);
  }
}
