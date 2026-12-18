import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/storage/local_storage_service.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/core/utils/app_types.dart';
import 'package:mommies_groub/features/ai_assistant/data/datasources/ai_assistant_remote_data_source.dart';
import 'package:mommies_groub/features/ai_assistant/data/repositories/ai_assistant_repository_impl.dart';
import 'package:mommies_groub/features/ai_assistant/domain/entities/ai_chat_entities.dart';
import 'package:mommies_groub/features/calendar/data/datasources/calendar_local_data_source.dart';
import 'package:mommies_groub/features/calendar/data/repositories/calendar_repository_impl.dart';

class MockAiRemoteDataSource extends Mock implements AiAssistantRemoteDataSource {}

void main() {
  late Directory tempDir;
  late LocalStorageService storage;
  late MockAiRemoteDataSource mockRemote;
  late CalendarRepositoryImpl calRepo;
  late AiAssistantRepositoryImpl aiRepo;

  const testContext = ChildContext(
    childId: 'c_adam',
    childName: 'Adam',
    ageBand: AgeBand.toddler,
    milestonesAchievedCount: 5,
    observationsCount: 2,
  );

  setUpAll(() {
    registerFallbackValue(testContext);
  });

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('mindbloom_ai_cal_test_');
    Hive.init(tempDir.path);
    storage = LocalStorageService();
    await storage.init();

    mockRemote = MockAiRemoteDataSource();
    calRepo = CalendarRepositoryImpl(CalendarLocalDataSourceImpl(storage));
    aiRepo = AiAssistantRepositoryImpl(
      mockRemote,
      storage,
      calendarRepository: calRepo,
    );
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('AI Assistant + Hive Calendar & Offline Persistence Integration', () {
    test('monitoring tasks sync to Hive calendar and chat history persists across reads',
        () async {
      when(() => mockRemote.sendMessage(
            text: any(named: 'text'),
            context: any(named: 'context'),
            conversationId: any(named: 'conversationId'),
            history: any(named: 'history'),
          )).thenAnswer(
        (_) async => ChatMessage(
          id: 'ai_1',
          text: 'Try daily joint attention check-ins.',
          isUser: false,
          timestamp: DateTime(2026, 12, 18, 10, 0),
          triageLevel: TriageLevel.orange,
          conversationId: 'conv-123',
          monitoringTasks: const [
            AiMonitoringTask(
              title: 'Log new words daily',
              description: 'Note gestures and words.',
              frequency: 'Daily',
              durationDays: 7,
            ),
          ],
        ),
      );

      final reply = await aiRepo.sendMessage(
        userMessage: 'My child says only 3 words',
        context: testContext,
      );

      expect(reply.triageLevel, TriageLevel.orange);

      // Verify calendar_box received the AI monitoring task
      final events = await calRepo.getEvents(childId: 'c_adam');
      expect(events.length, 1);
      expect(events.first.type, CalendarEntryType.aiTask);
      expect(events.first.title, 'Log new words daily');

      // Verify chat history persisted in ai_chat_box
      final history = await aiRepo.getHistory('c_adam');
      expect(history.length, 2);
      expect(history.first.isUser, isTrue);
      expect(history.last.text, 'Try daily joint attention check-ins.');
    });

    test('returns friendly offline fallback reply when network is unreachable', () async {
      when(() => mockRemote.sendMessage(
            text: any(named: 'text'),
            context: any(named: 'context'),
            conversationId: any(named: 'conversationId'),
            history: any(named: 'history'),
          )).thenThrow(
        Exception(
          'Cannot reach Bloom AI right now. Please check your connection and try again.',
        ),
      );

      final reply = await aiRepo.sendMessage(
        userMessage: 'How can I help with bedtime?',
        context: testContext,
      );

      expect(reply.isUser, isFalse);
      expect(reply.text, contains('offline'));
      expect(reply.text, contains('123'));

      final history = await aiRepo.getHistory('c_adam');
      expect(history.length, 2);
    });
  });
}
