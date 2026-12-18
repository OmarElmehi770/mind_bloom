import 'package:equatable/equatable.dart';

import '../../domain/entities/ai_chat_entities.dart';

sealed class AiAssistantEvent extends Equatable {
  const AiAssistantEvent();

  @override
  List<Object?> get props => [];
}

final class AiChatInitialized extends AiAssistantEvent {
  const AiChatInitialized(this.context);

  final ChildContext context;

  @override
  List<Object?> get props => [context];
}

final class AiMessageSent extends AiAssistantEvent {
  const AiMessageSent({required this.text, required this.context});

  final String text;
  final ChildContext context;

  @override
  List<Object?> get props => [text, context];
}

final class AiEmergencyCleared extends AiAssistantEvent {
  const AiEmergencyCleared();
}

final class AiErrorCleared extends AiAssistantEvent {
  const AiErrorCleared();
}

final class AiChatReset extends AiAssistantEvent {
  const AiChatReset(this.context);

  final ChildContext context;

  @override
  List<Object?> get props => [context];
}
