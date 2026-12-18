import '../entities/ai_chat_entities.dart';

abstract interface class AiAssistantRepository {
  Future<ChatMessage> sendMessage({
    required String userMessage,
    required ChildContext context,
  });

  Future<List<ChatMessage>> getHistory(String childId);

  Future<void> clearHistory(String childId);

  Future<void> scheduleMonitoringPlan({
    required String childId,
    required String childName,
    required String planTitle,
    required String taskTitle,
    required String gameTitle,
    required DateTime scheduledDate,
  });
}
