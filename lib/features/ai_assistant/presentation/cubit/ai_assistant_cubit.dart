import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/entities/ai_chat_entities.dart';
import '../../domain/repositories/ai_assistant_repository.dart';
import '../../domain/services/emergency_keyword_detector.dart';
import 'ai_assistant_state.dart';

class AiAssistantCubit extends Cubit<AiAssistantState> {
  AiAssistantCubit({
    required AiAssistantRepository repository,
    this.detector = const EmergencyKeywordDetector(),
    this.uuid = const Uuid(),
  }) : _repo = repository,
       super(AiAssistantInitial());

  final AiAssistantRepository _repo;
  final EmergencyKeywordDetector detector;
  final Uuid uuid;

  Future<void> initChat(ChildContext context) async {
    if (state is AiAssistantLoading) return;
    if (state is AiAssistantSuccess) {
      final current = state as AiAssistantSuccess;
      if (current.activeChildId == context.childId &&
          current.messages.isNotEmpty) {
        return;
      }
    }

    emit(AiAssistantLoading());

    try {
      final saved = await _repo.getHistory(context.childId);
      if (saved.isNotEmpty) {
        emit(
          AiAssistantSuccess(activeChildId: context.childId, messages: saved),
        );
        return;
      }
    } catch (_) {}

    final initialGreeting = ChatMessage(
      id: 'msg_welcome',
      text:
          'Hello! I\'m Bloom, your early childhood developmental partner. I\'m actively tracking ${context.childName}\'s milestones (${context.ageBand.label}).\n\nHow can I support you and ${context.childName} today? Ask me about speech progress, sensory habits, bedtime routines, or any behavior you\'ve observed.',
      isUser: false,
      timestamp: DateTime.now(),
    );

    emit(
      AiAssistantSuccess(
        activeChildId: context.childId,
        messages: [initialGreeting],
      ),
    );
  }

  Future<void> sendMessage({
    required String text,
    required ChildContext context,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    if (state is AiAssistantLoading ||
        (state is AiAssistantSuccess &&
            (state as AiAssistantSuccess).isTyping)) {
      return;
    }

    final currentMessages = state is AiAssistantSuccess
        ? (state as AiAssistantSuccess).messages
        : <ChatMessage>[];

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

      emit(
        AiAssistantSuccess(
          activeChildId: context.childId,
          messages: [...currentMessages, userMsg, emergencyMsg],
          emergencyTriggered: true,
          emergencyScenario: emergencyResult.scenario,
        ),
      );
      return;
    }

    final userMsg = ChatMessage(
      id: 'msg_${uuid.v4().substring(0, 8)}',
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );
    final messagesWithUser = [...currentMessages, userMsg];

    emit(
      AiAssistantSuccess(
        activeChildId: context.childId,
        messages: messagesWithUser,
        isTyping: true,
      ),
    );

    try {
      final aiResponse = await _repo.sendMessage(
        userMessage: trimmed,
        context: context,
      );
      final isBackendEmergency =
          aiResponse.isEmergency || aiResponse.emergencyInfo != null;
      emit(
        AiAssistantSuccess(
          activeChildId: context.childId,
          messages: [...messagesWithUser, aiResponse],
          isTyping: false,
          emergencyTriggered: isBackendEmergency,
          emergencyScenario: isBackendEmergency
              ? (aiResponse.emergencyInfo?.scenario ??
                    EmergencyScenario.general)
              : null,
          emergencyInfo: isBackendEmergency ? aiResponse.emergencyInfo : null,
        ),
      );
    } catch (e) {
      emit(
        AiAssistantSuccess(
          activeChildId: context.childId,
          messages: messagesWithUser,
          isTyping: false,
          errorMessage: cleanErrorMessage(e),
        ),
      );
    }
  }

  void clearEmergency() {
    if (state is! AiAssistantSuccess) return;
    final current = state as AiAssistantSuccess;
    emit(
      AiAssistantSuccess(
        activeChildId: current.activeChildId,
        messages: current.messages,
        isTyping: current.isTyping,
        emergencyTriggered: false,
        errorMessage: current.errorMessage,
      ),
    );
  }

  void clearError() {
    if (state is! AiAssistantSuccess) return;
    final current = state as AiAssistantSuccess;
    if (current.errorMessage == null) return;
    emit(
      AiAssistantSuccess(
        activeChildId: current.activeChildId,
        messages: current.messages,
        isTyping: current.isTyping,
        emergencyTriggered: current.emergencyTriggered,
        emergencyScenario: current.emergencyScenario,
        emergencyInfo: current.emergencyInfo,
      ),
    );
  }

  Future<void> resetChat(ChildContext context) async {
    if (state is AiAssistantLoading) return;
    try {
      await _repo.clearHistory(context.childId);
    } catch (_) {}
    emit(AiAssistantInitial());
    await initChat(context);
  }
}
