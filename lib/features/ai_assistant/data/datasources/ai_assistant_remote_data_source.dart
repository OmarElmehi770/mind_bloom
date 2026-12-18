import '../../domain/entities/ai_chat_entities.dart';

abstract interface class AiAssistantRemoteDataSource {
  Future<ChatMessage> sendMessage({
    required String text,
    required ChildContext context,
    String? conversationId,
    List<ChatMessage> history = const [],
  });

  Future<void> clearConversation(String conversationId);
}
