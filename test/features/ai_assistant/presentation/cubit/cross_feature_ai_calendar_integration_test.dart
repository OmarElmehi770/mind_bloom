import 'package:flutter_test/flutter_test.dart';
import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/mock/mock_database.dart';
import 'package:mommies_groub/core/mock/mock_latency.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/features/ai_assistant/data/datasources/mock_ai_triage_engine.dart';
import 'package:mommies_groub/features/ai_assistant/data/repositories/ai_assistant_repository_impl.dart';
import 'package:mommies_groub/features/ai_assistant/domain/entities/ai_chat_entities.dart';
import 'package:mommies_groub/features/calendar/data/datasources/calendar_remote_data_source.dart';
import 'package:mommies_groub/features/calendar/data/repositories/calendar_repository_impl.dart';

void main() {
  late MockDatabase db;
  late MockAiTriageEngine aiEngine;
  late AiAssistantRepositoryImpl aiRepo;
  late CalendarRemoteDataSource calDataSource;
  late CalendarRepositoryImpl calRepo;

  const testContext = ChildContext(
    childId: 'c_adam',
    childName: 'Adam',
    ageBand: AgeBand.toddler,
    milestonesAchievedCount: 5,
    observationsCount: 2,
  );

  setUp(() async {
    db = MockDatabase();
    aiEngine = MockAiTriageEngine(db, MockLatency.none());
    aiRepo = AiAssistantRepositoryImpl(aiEngine, db);
    calDataSource = CalendarRemoteDataSourceImpl(db, MockLatency.none());
    calRepo = CalendarRepositoryImpl(calDataSource);
  });

  group('Cross-Feature AI Assistant & Calendar Integration', () {
    test('Orange triage automatically populates tasks and calendar events in MockDatabase', () async {
      // 1. Initial calendar events for child should be 0
      final initialEventsResult = await calRepo.getEvents(childId: 'c_adam');
      expect(initialEventsResult.isOk, isTrue);
      initialEventsResult.fold((f) => fail(f.message), (events) {
        expect(events, isEmpty);
      });

      // 2. Send moderate concern triggering Orange Triage in AI Assistant
      final aiResult = await aiRepo.sendMessage(
        userMessage: 'My child has a speech delay and only speaks 3 words at age 2',
        context: testContext,
      );

      expect(aiResult.isOk, isTrue);
      aiResult.fold((f) => fail(f.message), (msg) {
        expect(msg.triageLevel, TriageLevel.orange);
        expect(msg.monitoringPlan, isNotNull);
      });

      // 3. Calendar repository query should now return the scheduled game session
      final updatedEventsResult = await calRepo.getEvents(childId: 'c_adam');
      expect(updatedEventsResult.isOk, isTrue);
      updatedEventsResult.fold((f) => fail(f.message), (events) {
        expect(events.length, 1);
        final event = events.first;
        expect(event.type, CalendarEntryType.game);
        expect(event.childId, 'c_adam');
        expect(event.title, contains('Memory Match'));
        expect(event.isCompleted, isFalse);
      });

      // 4. Verify tasks table also has the corresponding activity task
      final tasks = db.where('tasks', (r) => r['childId'] == 'c_adam');
      expect(tasks.length, 1);
      expect(tasks.first['title'], contains('Joint Attention'));

      // 5. Verify observation was recorded in child observations
      final observations = db.where('observations', (r) => r['childId'] == 'c_adam');
      expect(observations.length, 1);
      expect(observations.first['text'], contains('Bloom AI established structured monitoring plan'));
    });
  });
}
