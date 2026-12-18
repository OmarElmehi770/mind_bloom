import 'package:equatable/equatable.dart';

import '../../domain/entities/ai_chat_entities.dart';
import '../../domain/services/emergency_keyword_detector.dart';

enum AiAssistantStatus { initial, ready, busy, failure }

class AiAssistantState extends Equatable {
  const AiAssistantState({
    this.status = AiAssistantStatus.initial,
    this.messages = const [],
    this.isTyping = false,
    this.emergencyTriggered = false,
    this.emergencyScenario,
    this.emergencyInfo,
    this.errorMessage,
  });

  final AiAssistantStatus status;
  final List<ChatMessage> messages;
  final bool isTyping;
  final bool emergencyTriggered;
  final EmergencyScenario? emergencyScenario;
  final AiEmergencyInfo? emergencyInfo;
  final String? errorMessage;

  AiAssistantState copyWith({
    AiAssistantStatus? status,
    List<ChatMessage>? messages,
    bool? isTyping,
    bool? emergencyTriggered,
    EmergencyScenario? emergencyScenario,
    AiEmergencyInfo? emergencyInfo,
    String? errorMessage,
    bool clearEmergency = false,
    bool clearError = false,
  }) {
    return AiAssistantState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      emergencyTriggered: emergencyTriggered ?? this.emergencyTriggered,
      emergencyScenario:
          clearEmergency ? null : (emergencyScenario ?? this.emergencyScenario),
      emergencyInfo: clearEmergency ? null : (emergencyInfo ?? this.emergencyInfo),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        messages,
        isTyping,
        emergencyTriggered,
        emergencyScenario,
        emergencyInfo,
        errorMessage,
      ];
}
