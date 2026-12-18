import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/entities/ai_chat_entities.dart';
import '../../domain/repositories/ai_assistant_repository.dart';
import '../../domain/services/emergency_keyword_detector.dart';
import 'ai_assistant_event.dart';
import 'ai_assistant_state.dart';

class AiAssistantBloc extends Bloc<AiAssistantEvent, AiAssistantState> {
  AiAssistantBloc({
    required AiAssistantRepository repository,
    this.detector = const EmergencyKeywordDetector(),
    this.uuid = const Uuid(),
  })  : _repo = repository,
        super(const AiAssistantState()) {
    on<AiChatInitialized>(_onInitialized);
    on<AiMessageSent>(_onMessageSent);
    on<AiEmergencyCleared>(_onEmergencyCleared);
    on<AiErrorCleared>(_onErrorCleared);
    on<AiChatReset>(_onReset);
  }

  final AiAssistantRepository _repo;
  final EmergencyKeywordDetector detector;
  final Uuid uuid;

  Future<void> _onInitialized(
    AiChatInitialized event,
    Emitter<AiAssistantState> emit,
  ) async {
    if (state.activeChildId == event.context.childId && state.messages.isNotEmpty) {
      return;
    }

    try {
      final saved = await _repo.getHistory(event.context.childId);
      if (saved.isNotEmpty) {
        emit(state.copyWith(
          status: AiAssistantStatus.ready,
          activeChildId: event.context.childId,
          messages: saved,
        ));
        return;
      }
    } catch (_) {}

    final initialGreeting = ChatMessage(
      id: 'msg_welcome',
      text:
          'Hello! I\'m Bloom, your early childhood developmental partner. I\'m actively tracking ${event.context.childName}\'s milestones (${event.context.ageBand.label}).\n\nHow can I support you and ${event.context.childName} today? Ask me about speech progress, sensory habits, bedtime routines, or any behavior you\'ve observed.',
      isUser: false,
      timestamp: DateTime.now(),
    );

    emit(state.copyWith(
      status: AiAssistantStatus.ready,
      activeChildId: event.context.childId,
      messages: [initialGreeting],
    ));
  }

  Future<void> _onMessageSent(
    AiMessageSent event,
    Emitter<AiAssistantState> emit,
  ) async {
    final trimmed = event.text.trim();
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
        activeChildId: event.context.childId,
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
      activeChildId: event.context.childId,
      messages: [...state.messages, userMsg],
      isTyping: true,
      status: AiAssistantStatus.busy,
      clearError: true,
    ));

    try {
      final aiResponse = await _repo.sendMessage(
        userMessage: trimmed,
        context: event.context,
      );
      final isBackendEmergency =
          aiResponse.isEmergency || aiResponse.emergencyInfo != null;
      emit(state.copyWith(
        isTyping: false,
        status: AiAssistantStatus.ready,
        activeChildId: event.context.childId,
        messages: [...state.messages, aiResponse],
        emergencyTriggered: isBackendEmergency,
        emergencyScenario: isBackendEmergency
            ? (aiResponse.emergencyInfo?.scenario ?? EmergencyScenario.general)
            : null,
        emergencyInfo: isBackendEmergency ? aiResponse.emergencyInfo : null,
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        isTyping: false,
        status: AiAssistantStatus.failure,
        errorMessage: cleanErrorMessage(e),
      ));
    }
  }

  void _onEmergencyCleared(
    AiEmergencyCleared event,
    Emitter<AiAssistantState> emit,
  ) {
    emit(state.copyWith(
      emergencyTriggered: false,
      clearEmergency: true,
    ));
  }

  void _onErrorCleared(
    AiErrorCleared event,
    Emitter<AiAssistantState> emit,
  ) {
    if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }
  }

  Future<void> _onReset(
    AiChatReset event,
    Emitter<AiAssistantState> emit,
  ) async {
    try {
      await _repo.clearHistory(event.context.childId);
    } catch (_) {}
    emit(const AiAssistantState());
    add(AiChatInitialized(event.context));
  }
}
