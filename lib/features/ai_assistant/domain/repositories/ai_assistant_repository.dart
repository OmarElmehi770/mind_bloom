import 'package:mommies_groub/core/result/result.dart';
import '../entities/ai_chat_entities.dart';

abstract interface class AiAssistantRepository {
  Future<Result<ChatMessage>> sendMessage({
    required String userMessage,
    required ChildContext context,
  });

  Future<Result<List<ChatMessage>>> getHistory(String childId);

  Future<Result<void>> clearHistory(String childId);

  Future<Result<void>> scheduleMonitoringPlan({
    required String childId,
    required String childName,
    required String planTitle,
    required String taskTitle,
    required String gameTitle,
    required DateTime scheduledDate,
  });
}
