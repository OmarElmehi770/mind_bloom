import 'package:uuid/uuid.dart';

import 'package:mommies_groub/core/result/result.dart';
import '../entities/ai_chat_entities.dart';
import '../repositories/ai_assistant_repository.dart';
import '../services/emergency_keyword_detector.dart';

class ProcessChatMessageParams {
  const ProcessChatMessageParams({
    required this.text,
    required this.context,
  });

  final String text;
  final ChildContext context;
}

class ProcessChatMessageUseCase {
  const ProcessChatMessageUseCase(
    this._repository, {
    this.detector = const EmergencyKeywordDetector(),
    this.uuid = const Uuid(),
  });

  final AiAssistantRepository _repository;
  final EmergencyKeywordDetector detector;
  final Uuid uuid;

  Future<Result<ChatMessage>> call(ProcessChatMessageParams params) async {
    // 1. Mandatory client-side emergency intercept BEFORE AI dispatch (FR-13)
    final emergencyResult = detector.check(params.text);
    if (emergencyResult.isEmergency) {
      return Ok(ChatMessage(
        id: 'msg_${uuid.v4().substring(0, 8)}',
        text: 'EMERGENCY DETECTED: ${emergencyResult.scenario.title}. ${emergencyResult.scenario.immediateAction} Calling Egypt Ambulance 123.',
        isUser: false,
        timestamp: DateTime.now(),
        isEmergency: true,
      ));
    }

    // 2. Triage & conversational engine
    return _repository.sendMessage(
      userMessage: params.text,
      context: params.context,
    );
  }
}

class ScheduleMonitoringPlanParams {
  const ScheduleMonitoringPlanParams({
    required this.childId,
    required this.childName,
    required this.planTitle,
    required this.taskTitle,
    required this.gameTitle,
    required this.scheduledDate,
  });

  final String childId;
  final String childName;
  final String planTitle;
  final String taskTitle;
  final String gameTitle;
  final DateTime scheduledDate;
}

class ScheduleMonitoringPlanUseCase {
  const ScheduleMonitoringPlanUseCase(this._repository);

  final AiAssistantRepository _repository;

  Future<Result<void>> call(ScheduleMonitoringPlanParams params) {
    return _repository.scheduleMonitoringPlan(
      childId: params.childId,
      childName: params.childName,
      planTitle: params.planTitle,
      taskTitle: params.taskTitle,
      gameTitle: params.gameTitle,
      scheduledDate: params.scheduledDate,
    );
  }
}

class ClearChatHistoryUseCase {
  const ClearChatHistoryUseCase(this._repository);

  final AiAssistantRepository _repository;

  Future<Result<void>> call(String childId) => _repository.clearHistory(childId);
}
