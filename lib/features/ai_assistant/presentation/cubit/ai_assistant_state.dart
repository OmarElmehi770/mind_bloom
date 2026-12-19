import '../../domain/entities/ai_chat_entities.dart';
import '../../domain/services/emergency_keyword_detector.dart';

abstract class AiAssistantState {}

class AiAssistantInitial extends AiAssistantState {}

class AiAssistantLoading extends AiAssistantState {}

class AiAssistantSuccess extends AiAssistantState {
  final String? activeChildId;
  final List<ChatMessage> messages;
  final bool isTyping;
  final bool emergencyTriggered;
  final EmergencyScenario? emergencyScenario;
  final AiEmergencyInfo? emergencyInfo;
  final String? errorMessage;

  AiAssistantSuccess({
    this.activeChildId,
    required this.messages,
    this.isTyping = false,
    this.emergencyTriggered = false,
    this.emergencyScenario,
    this.emergencyInfo,
    this.errorMessage,
  });
}

class AiAssistantError extends AiAssistantState {
  final String message;
  AiAssistantError({required this.message});
}
