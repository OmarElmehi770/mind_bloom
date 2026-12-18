import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/features/ai_assistant/domain/entities/ai_chat_entities.dart';
import 'package:mommies_groub/features/ai_assistant/domain/services/emergency_keyword_detector.dart';
import 'package:mommies_groub/features/ai_assistant/domain/usecases/ai_assistant_usecases.dart';
import 'package:mommies_groub/features/ai_assistant/presentation/cubit/ai_assistant_cubit.dart';
import 'package:mommies_groub/features/ai_assistant/presentation/cubit/ai_assistant_state.dart';

class MockProcessChatMessageUseCase extends Mock implements ProcessChatMessageUseCase {}

class MockClearChatHistoryUseCase extends Mock implements ClearChatHistoryUseCase {}

void main() {
  late MockProcessChatMessageUseCase mockUseCase;
  late MockClearChatHistoryUseCase mockClearUseCase;
  late AiAssistantCubit cubit;

  const testContext = ChildContext(
    childId: 'c_adam',
    childName: 'Adam',
    ageBand: AgeBand.toddler,
    milestonesAchievedCount: 6,
    observationsCount: 2,
  );

  setUpAll(() {
    registerFallbackValue(const ProcessChatMessageParams(
      text: '',
      context: testContext,
    ));
  });

  setUp(() {
    mockUseCase = MockProcessChatMessageUseCase();
    mockClearUseCase = MockClearChatHistoryUseCase();
    cubit = AiAssistantCubit(
      processChatMessage: mockUseCase,
      clearChatHistory: mockClearUseCase,
      detector: const EmergencyKeywordDetector(),
    );
  });

  tearDown(() => cubit.close());

  group('AiAssistantCubit', () {
    test('initial state has empty messages and not typing', () {
      expect(cubit.state.messages, isEmpty);
      expect(cubit.state.isTyping, isFalse);
      expect(cubit.state.emergencyTriggered, isFalse);
    });

    test('initChat populates personalized greeting for active child', () {
      cubit.initChat(testContext);

      expect(cubit.state.messages.length, 1);
      expect(cubit.state.messages.first.text, contains('Adam'));
      expect(cubit.state.messages.first.isUser, isFalse);
      expect(cubit.state.status, AiAssistantStatus.ready);
    });

    test('client-side emergency intercept immediately raises emergencyTriggered', () async {
      await cubit.sendMessage(
        text: 'Help my child is choking on food!',
        context: testContext,
      );

      expect(cubit.state.emergencyTriggered, isTrue);
      expect(cubit.state.emergencyScenario, EmergencyScenario.choking);
      expect(cubit.state.messages.last.isEmergency, isTrue);
      verifyNever(() => mockUseCase.call(any()));
    });

    test('sendMessage runs normal chat flow through use case', () async {
      final aiResponse = ChatMessage(
        id: 'msg_ai_1',
        text: 'Here are 3 ways to help bedtime.',
        isUser: false,
        timestamp: DateTime.now(),
        triageLevel: TriageLevel.green,
      );

      when(() => mockUseCase.call(any())).thenAnswer((_) async => Ok(aiResponse));

      await cubit.sendMessage(
        text: 'How can I fix bedtime?',
        context: testContext,
      );

      expect(cubit.state.isTyping, isFalse);
      expect(cubit.state.messages.length, 2);
      expect(cubit.state.messages.first.isUser, isTrue);
      expect(cubit.state.messages.last.isUser, isFalse);
      expect(cubit.state.messages.last.triageLevel, TriageLevel.green);
      verify(() => mockUseCase.call(any())).called(1);
    });

    test('clearEmergencyFlag resets emergencyTriggered', () async {
      await cubit.sendMessage(
        text: 'She had a seizure!',
        context: testContext,
      );
      expect(cubit.state.emergencyTriggered, isTrue);

      cubit.clearEmergencyFlag();
      expect(cubit.state.emergencyTriggered, isFalse);
      expect(cubit.state.emergencyInfo, isNull);
    });

    test('backend emergency payload raises emergencyTriggered with emergencyInfo',
        () async {
      const info = AiEmergencyInfo(
        emergencyType: 'choking',
        emergencyNumber: '123',
        title: '⚠️ حالة طارئة',
        message: 'اتصل بـ 123',
        firstAidSteps: ['Step 1'],
      );
      when(() => mockUseCase.call(any())).thenAnswer(
        (_) async => Ok(
          ChatMessage(
            id: 'msg_emg_1',
            text: 'اتصل بـ 123',
            isUser: false,
            timestamp: DateTime.now(),
            isEmergency: true,
            emergencyInfo: info,
            detectedLanguage: 'ar',
          ),
        ),
      );

      await cubit.sendMessage(text: 'طفلي مش بيتنفس كويس', context: testContext);

      expect(cubit.state.emergencyTriggered, isTrue);
      expect(cubit.state.emergencyInfo, info);
      expect(cubit.state.emergencyScenario, EmergencyScenario.choking);
    });

    test('resetChat invokes ClearChatHistoryUseCase and reinitializes greeting',
        () async {
      when(() => mockClearUseCase.call('c_adam'))
          .thenAnswer((_) async => const Ok(null));

      await cubit.resetChat(testContext);

      verify(() => mockClearUseCase.call('c_adam')).called(1);
      expect(cubit.state.messages.length, 1);
      expect(cubit.state.messages.first.id, 'msg_welcome');
    });
  });
}
