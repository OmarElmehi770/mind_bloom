import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/core/utils/app_types.dart';
import 'package:mommies_groub/features/ai_assistant/domain/entities/ai_chat_entities.dart';
import 'package:mommies_groub/features/ai_assistant/domain/repositories/ai_assistant_repository.dart';
import 'package:mommies_groub/features/ai_assistant/domain/services/emergency_keyword_detector.dart';
import 'package:mommies_groub/features/ai_assistant/presentation/bloc/ai_assistant_bloc.dart';
import 'package:mommies_groub/features/ai_assistant/presentation/bloc/ai_assistant_event.dart';
import 'package:mommies_groub/features/ai_assistant/presentation/bloc/ai_assistant_state.dart';

class MockAiAssistantRepository extends Mock implements AiAssistantRepository {}

void main() {
  late MockAiAssistantRepository mockRepo;
  late AiAssistantBloc bloc;

  const testContext = ChildContext(
    childId: 'c_adam',
    childName: 'Adam',
    ageBand: AgeBand.toddler,
    milestonesAchievedCount: 6,
    observationsCount: 2,
  );

  setUpAll(() {
    registerFallbackValue(testContext);
  });

  setUp(() {
    mockRepo = MockAiAssistantRepository();
    when(() => mockRepo.getHistory(any())).thenAnswer((_) async => const []);
    bloc = AiAssistantBloc(
      repository: mockRepo,
      detector: const EmergencyKeywordDetector(),
    );
  });

  tearDown(() => bloc.close());

  group('AiAssistantBloc', () {
    test('initial state has empty messages and not typing', () {
      expect(bloc.state.messages, isEmpty);
      expect(bloc.state.isTyping, isFalse);
      expect(bloc.state.emergencyTriggered, isFalse);
    });

    test('AiChatInitialized populates personalized greeting when no history is saved', () async {
      final done = bloc.stream.first;
      bloc.add(const AiChatInitialized(testContext));
      await done;

      expect(bloc.state.messages.length, 1);
      expect(bloc.state.activeChildId, 'c_adam');
      expect(bloc.state.messages.first.text, contains('Adam'));
      expect(bloc.state.messages.first.isUser, isFalse);
      expect(bloc.state.status, AiAssistantStatus.ready);
    });

    test('AiChatInitialized restores persisted history when available', () async {
      final saved = [
        ChatMessage(
          id: 'm1',
          text: 'Saved user question',
          isUser: true,
          timestamp: DateTime(2026, 12, 1),
        ),
        ChatMessage(
          id: 'm2',
          text: 'Saved AI reply',
          isUser: false,
          timestamp: DateTime(2026, 12, 1),
        ),
      ];
      when(() => mockRepo.getHistory('c_adam')).thenAnswer((_) async => saved);

      final done = bloc.stream.first;
      bloc.add(const AiChatInitialized(testContext));
      await done;

      expect(bloc.state.messages.length, 2);
      expect(bloc.state.messages.first.text, 'Saved user question');
      expect(bloc.state.activeChildId, 'c_adam');
    });

    test('client-side emergency intercept immediately raises emergencyTriggered', () async {
      final done = bloc.stream.first;
      bloc.add(const AiMessageSent(
        text: 'Help my child is choking on food!',
        context: testContext,
      ));
      await done;

      expect(bloc.state.emergencyTriggered, isTrue);
      expect(bloc.state.emergencyScenario, EmergencyScenario.choking);
      expect(bloc.state.messages.last.isEmergency, isTrue);
      verifyNever(() => mockRepo.sendMessage(
            userMessage: any(named: 'userMessage'),
            context: any(named: 'context'),
          ));
    });

    test('AiMessageSent runs normal chat flow through repository', () async {
      final aiResponse = ChatMessage(
        id: 'msg_ai_1',
        text: 'Here are 3 ways to help bedtime.',
        isUser: false,
        timestamp: DateTime.now(),
        triageLevel: TriageLevel.green,
      );

      when(() => mockRepo.sendMessage(
            userMessage: any(named: 'userMessage'),
            context: any(named: 'context'),
          )).thenAnswer((_) async => aiResponse);

      final done = bloc.stream.firstWhere((s) => !s.isTyping && s.messages.length == 2);
      bloc.add(const AiMessageSent(
        text: 'How can I fix bedtime?',
        context: testContext,
      ));
      await done;

      expect(bloc.state.isTyping, isFalse);
      expect(bloc.state.messages.length, 2);
      expect(bloc.state.messages.first.isUser, isTrue);
      expect(bloc.state.messages.last.isUser, isFalse);
      expect(bloc.state.messages.last.triageLevel, TriageLevel.green);
      verify(() => mockRepo.sendMessage(
            userMessage: 'How can I fix bedtime?',
            context: testContext,
          )).called(1);
    });

    test('AiEmergencyCleared resets emergencyTriggered', () async {
      final triggered = bloc.stream.first;
      bloc.add(const AiMessageSent(
        text: 'She had a seizure!',
        context: testContext,
      ));
      await triggered;
      expect(bloc.state.emergencyTriggered, isTrue);

      final cleared = bloc.stream.first;
      bloc.add(const AiEmergencyCleared());
      await cleared;
      expect(bloc.state.emergencyTriggered, isFalse);
      expect(bloc.state.emergencyInfo, isNull);
    });

    test('backend emergency payload raises emergencyTriggered with emergencyInfo', () async {
      const info = AiEmergencyInfo(
        emergencyType: 'choking',
        emergencyNumber: '123',
        title: '⚠️ حالة طارئة',
        message: 'اتصل بـ 123',
        firstAidSteps: ['Step 1'],
      );
      when(() => mockRepo.sendMessage(
            userMessage: any(named: 'userMessage'),
            context: any(named: 'context'),
          )).thenAnswer(
        (_) async => ChatMessage(
          id: 'msg_emg_1',
          text: 'اتصل بـ 123',
          isUser: false,
          timestamp: DateTime.now(),
          isEmergency: true,
          emergencyInfo: info,
          detectedLanguage: 'ar',
        ),
      );

      final done = bloc.stream.firstWhere((s) => s.emergencyTriggered);
      bloc.add(const AiMessageSent(
        text: 'طفلي مش بيتنفس كويس',
        context: testContext,
      ));
      await done;

      expect(bloc.state.emergencyTriggered, isTrue);
      expect(bloc.state.emergencyInfo, info);
      expect(bloc.state.emergencyScenario, EmergencyScenario.choking);
    });

    test('AiChatReset clears history and reinitializes greeting', () async {
      when(() => mockRepo.clearHistory('c_adam')).thenAnswer((_) async {});

      final done = bloc.stream.firstWhere(
        (s) => s.messages.length == 1 && s.messages.first.id == 'msg_welcome',
      );
      bloc.add(const AiChatReset(testContext));
      await done;

      verify(() => mockRepo.clearHistory('c_adam')).called(1);
      expect(bloc.state.messages.length, 1);
      expect(bloc.state.messages.first.id, 'msg_welcome');
    });
  });
}
