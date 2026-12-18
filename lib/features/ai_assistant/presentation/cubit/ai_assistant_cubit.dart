import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/ai_chat_entities.dart';
import '../../domain/services/emergency_keyword_detector.dart';
import '../../domain/usecases/ai_assistant_usecases.dart';
import 'ai_assistant_state.dart';

class AiAssistantCubit extends Cubit<AiAssistantState> {
  AiAssistantCubit({
    required this.processChatMessage,
    this.clearChatHistory,
    this.detector = const EmergencyKeywordDetector(),
    this.uuid = const Uuid(),
  }) : super(const AiAssistantState());

  final ProcessChatMessageUseCase processChatMessage;
  final ClearChatHistoryUseCase? clearChatHistory;
  final EmergencyKeywordDetector detector;
  final Uuid uuid;

  void initChat(ChildContext context) {
    if (state.messages.isNotEmpty) return;

    final initialGreeting = ChatMessage(
      id: 'msg_welcome',
      text:
          'Hello! I\'m Bloom, your early childhood developmental partner. I\'m actively tracking ${context.childName}\'s milestones (${context.ageBand.label}).\n\nHow can I support you and ${context.childName} today? Ask me about speech progress, sensory habits, bedtime routines, or any behavior you\'ve observed.',
      isUser: false,
      timestamp: DateTime.now(),
    );

    emit(state.copyWith(
      status: AiAssistantStatus.ready,
      messages: [initialGreeting],
    ));
  }

  Future<void> sendMessage({
    required String text,
    required ChildContext context,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    // 1. Offline Client-Side Emergency Intercept BEFORE network call (FR-13)
    final emergencyResult = detector.check(trimmed);
    if (emergencyResult.isEmergency) {
      final userMsg = ChatMessage(
        id: 'msg_${uuid.v4().substring(0, 8)}',
        text: trimmed,
        isUser: true,
        timestamp: DateTime.now(),
      );
      final emergencyMsg = ChatMessage(
        id: 'msg_${uuid.v4().substring(0, 8)}',
        text:
            'EMERGENCY DETECTED: ${emergencyResult.scenario.title}. ${emergencyResult.scenario.immediateAction} Directing you to emergency services now.',
        isUser: false,
        timestamp: DateTime.now(),
        isEmergency: true,
      );

      emit(state.copyWith(
        messages: [...state.messages, userMsg, emergencyMsg],
        emergencyTriggered: true,
        emergencyScenario: emergencyResult.scenario,
        clearError: true,
      ));
      return;
    }

    // 2. Normal Chat Flow
    final userMsg = ChatMessage(
      id: 'msg_${uuid.v4().substring(0, 8)}',
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );

    emit(state.copyWith(
      messages: [...state.messages, userMsg],
      isTyping: true,
      status: AiAssistantStatus.busy,
      clearError: true,
    ));

    final result = await processChatMessage(ProcessChatMessageParams(
      text: trimmed,
      context: context,
    ));

    result.fold(
      (failure) {
        emit(state.copyWith(
          isTyping: false,
          status: AiAssistantStatus.failure,
          errorMessage: failure.message,
        ));
      },
      (aiResponse) {
        final isBackendEmergency =
            aiResponse.isEmergency || aiResponse.emergencyInfo != null;
        emit(state.copyWith(
          isTyping: false,
          status: AiAssistantStatus.ready,
          messages: [...state.messages, aiResponse],
          emergencyTriggered: isBackendEmergency,
          emergencyScenario: isBackendEmergency
              ? (aiResponse.emergencyInfo?.scenario ?? EmergencyScenario.general)
              : null,
          emergencyInfo: isBackendEmergency ? aiResponse.emergencyInfo : null,
          clearError: true,
        ));
      },
    );
  }

  void clearEmergencyFlag() {
    emit(state.copyWith(
      emergencyTriggered: false,
      clearEmergency: true,
    ));
  }

  void clearError() {
    if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }
  }

  Future<void> resetChat(ChildContext context) async {
    await clearChatHistory?.call(context.childId);
    emit(const AiAssistantState());
    initChat(context);
  }
}
