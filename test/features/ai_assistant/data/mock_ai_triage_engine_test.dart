import 'package:flutter_test/flutter_test.dart';
import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/mock/mock_database.dart';
import 'package:mommies_groub/core/mock/mock_latency.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/features/ai_assistant/data/datasources/mock_ai_triage_engine.dart';
import 'package:mommies_groub/features/ai_assistant/domain/entities/ai_chat_entities.dart';

void main() {
  late MockDatabase db;
  late MockAiTriageEngine engine;

  const testContext = ChildContext(
    childId: 'c_adam',
    childName: 'Adam',
    ageBand: AgeBand.toddler,
    milestonesAchievedCount: 5,
    observationsCount: 3,
  );

  setUp(() async {
    db = MockDatabase();
    // Pre-populate specialists and articles in db
    await db.insert('specialists', {
      'id': 'spec_1',
      'name': 'Dr. Mona El-Sayed',
      'title': 'Speech-Language Pathologist',
      'specialty': 'Speech & Communication',
      'rating': 4.9,
      'reviewCount': 120,
      'feeEgp': 650,
      'clinicLocation': 'Zamalek & Telehealth',
      'nextAvailable': 'Tomorrow 10:00 AM',
      'isVerified': true,
      'avatarInitials': 'ME',
    });

    await db.insert('articles', {
      'id': 'art_1',
      'title': 'Supporting Early Language Growth',
      'category': 'Speech & Language',
      'readTimeMinutes': 5,
      'summary': 'Simple daily strategies for language development.',
    });

    engine = MockAiTriageEngine(db, MockLatency.none());
  });

  group('MockAiTriageEngine', () {
    test('returns Low-Confidence clarifying questions when prompt is vague or too short', () async {
      final res = await engine.evaluate(
        text: 'help',
        context: testContext,
      );

      expect(res.clarifyingQuestions, isNotNull);
      expect(res.clarifyingQuestions!.length, 3);
      expect(res.text, contains('need a little more context'));
    });

    test('returns Out-of-Scope redirection for unrelated queries', () async {
      final res = await engine.evaluate(
        text: 'Can you give me a recipe for chocolate cake?',
        context: testContext,
      );

      expect(res.isOutOfScope, isTrue);
      expect(res.text, contains('early childhood developmental partner'));
    });

    test('returns Red Triage outcome with verified specialists for severe flags', () async {
      final res = await engine.evaluate(
        text: 'My toddler lost skills, stopped talking, and doesn\'t respond to name',
        context: testContext,
      );

      expect(res.triageLevel, TriageLevel.red);
      expect(res.specialists, isNotEmpty);
      expect(res.specialists.first.feeEgp, 650);
      expect(res.specialists.first.isVerified, isTrue);
      expect(res.text, contains('High Priority Developmental Referral'));
    });

    test('returns Orange Triage outcome with monitoring plan for moderate concerns', () async {
      final res = await engine.evaluate(
        text: 'He is 2 years old and only speaks few words with speech delay',
        context: testContext,
      );

      expect(res.triageLevel, TriageLevel.orange);
      expect(res.monitoringPlan, isNotNull);
      expect(res.monitoringPlan!.taskTitle, contains('Joint Attention'));
      expect(res.monitoringPlan!.gameTitle, contains('Memory Match'));
    });

    test('returns Green Triage outcome with article recommendation for normal queries', () async {
      final res = await engine.evaluate(
        text: 'How can I handle normal bedtime tantrums and sleeping routine?',
        context: testContext,
      );

      expect(res.triageLevel, TriageLevel.green);
      expect(res.suggestedArticle, isNotNull);
      expect(res.suggestedArticle!.id, 'art_1');
      expect(res.text, contains('very normal and common'));
    });
  });
}
