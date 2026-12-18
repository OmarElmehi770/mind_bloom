import 'package:uuid/uuid.dart';

import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/mock/mock_database.dart';
import 'package:mommies_groub/core/mock/mock_latency.dart';
import '../../domain/entities/ai_chat_entities.dart';
import 'ai_assistant_remote_data_source.dart';

class MockAiTriageEngine implements AiAssistantRemoteDataSource {
  MockAiTriageEngine(this._db, [MockLatency? latency, this.uuid = const Uuid()])
      : _latency = latency ?? MockLatency.none();

  final MockDatabase _db;
  final MockLatency _latency;
  final Uuid uuid;

  @override
  Future<ChatMessage> sendMessage({
    required String text,
    required ChildContext context,
    String? conversationId,
    List<ChatMessage> history = const [],
  }) =>
      evaluate(text: text, context: context);

  @override
  Future<void> clearConversation(String conversationId) async {}

  Future<ChatMessage> evaluate({
    required String text,
    required ChildContext context,
  }) async {
    await _latency();
    final lower = text.toLowerCase().trim();

    // 1. Low Confidence check (too short or vague)
    if (_isLowConfidence(lower)) {
      return ChatMessage(
        id: 'msg_${uuid.v4().substring(0, 8)}',
        text: 'I\'m here to help, but I need a little more context about ${context.childName} to give you accurate developmental guidance.\n\nCould you tell me:',
        isUser: false,
        timestamp: DateTime.now(),
        clarifyingQuestions: [
          'What specific behavior or reaction did you notice?',
          'How often does this occur (daily, during transitions, etc.)?',
          'How does ${context.childName} respond when you try to engage or comfort them?',
        ],
      );
    }

    // 2. Out of scope check
    if (_isOutOfScope(lower)) {
      return ChatMessage(
        id: 'msg_${uuid.v4().substring(0, 8)}',
        text: 'I\'m Bloom, your early childhood developmental partner! While I can\'t assist with cooking recipes, travel bookings, or general adult topics, I\'m here 24/7 for anything related to ${context.childName}\'s speech, motor skills, sensory milestones, and emotional health.\n\nFeel free to ask me anything about their growth!',
        isUser: false,
        timestamp: DateTime.now(),
        isOutOfScope: true,
      );
    }

    // 3. Red Triage check (severe or regressive red flags)
    if (_isRedTriage(lower)) {
      final specialists = _loadSpecialists();
      return ChatMessage(
        id: 'msg_${uuid.v4().substring(0, 8)}',
        text: 'Thank you for sharing this. Based on what you described with ${context.childName}, this falls under our High Priority Developmental Referral category.\n\nWhen speech regression, lack of response to name, or persistent non-engagement occur, early clinical evaluation provides the clearest picture and the most effective support. I\'ve matched you with verified accredited pediatric specialists in Egypt below:',
        isUser: false,
        timestamp: DateTime.now(),
        triageLevel: TriageLevel.red,
        specialists: specialists,
      );
    }

    // 4. Orange Triage check (moderate concern / structured monitoring)
    if (_isOrangeTriage(lower)) {
      final scheduledDate = DateTime.now().add(const Duration(hours: 4));
      return ChatMessage(
        id: 'msg_${uuid.v4().substring(0, 8)}',
        text: 'I understand your concern about ${context.childName}\'s progress. Toddlers develop on a continuum, but structured monitoring helps us catch patterns early and give you peace of mind.\n\nI have created a 2-week Structured Monitoring Routine and added the first interactive session to your Unified Calendar and Activities tasks:',
        isUser: false,
        timestamp: DateTime.now(),
        triageLevel: TriageLevel.orange,
        monitoringPlan: MonitoringPlanSnippet(
          planTitle: 'Early Speech & Social Interaction Routine',
          taskTitle: 'Joint Attention Mirror Play',
          gameTitle: 'Memory Match (Animal Pairs)',
          scheduledDate: scheduledDate,
        ),
      );
    }

    // 5. Green Triage (normal developmental guidance)
    final article = _loadArticle();
    return ChatMessage(
      id: 'msg_${uuid.v4().substring(0, 8)}',
      text: 'What you\'re describing with ${context.childName} is very normal and common for their age band (${context.ageBand.label})!\n\nHere are three practical, reassuring steps to try:\n\n1. Co-regulate first: Acknowledge their emotion with calm, short phrases ("I see you\'re frustrated").\n2. Offer two simple choices to foster independence (e.g., "blue cup or yellow cup?").\n3. Praise the effort immediately when they cooperate.\n\nI also found an evidence-based article in our Explore library that parents love:',
      isUser: false,
      timestamp: DateTime.now(),
      triageLevel: TriageLevel.green,
      suggestedArticle: article,
    );
  }

  bool _isLowConfidence(String query) {
    if (query.length < 10) return true;
    final vaguePhrases = [
      'help',
      'he is weird',
      'she is weird',
      'is he ok',
      'is she ok',
      'what is this',
      'idk',
      'i don\'t know',
      'something is wrong',
    ];
    return vaguePhrases.any((p) => query == p);
  }

  bool _isOutOfScope(String query) {
    final outOfScopeTerms = [
      'recipe',
      'cook',
      'restaurant',
      'flight',
      'hotel',
      'weather forecast',
      'homework math',
      'crypto',
      'stock price',
      'car repair',
    ];
    return outOfScopeTerms.any(query.contains);
  }

  bool _isRedTriage(String query) {
    final redPatterns = [
      'lost words',
      'stopped talking',
      'loss of speech',
      'regression',
      'lost skills',
      'never looks at me',
      'no eye contact ever',
      'doesn\'t respond to name',
      'does not respond to name',
      'head banging',
      'banging head',
      'flapping frantically',
      'aggressive biting',
      'self-harm',
    ];
    return redPatterns.any(query.contains);
  }

  bool _isOrangeTriage(String query) {
    final orangePatterns = [
      'speech delay',
      'not talking',
      'few words',
      'only 2 words',
      'only 3 words',
      'hardly speaks',
      'sensory',
      'sound sensitivity',
      'loud noises scare',
      'toe walking',
      'tiptoe',
      'meltdowns with clothing tags',
      'texture aversion',
      'transition',
      'doesn\'t point',
      'not pointing',
    ];
    return orangePatterns.any(query.contains);
  }

  List<SpecialistSnippet> _loadSpecialists() {
    final rows = _db.all('specialists');
    if (rows.isEmpty) {
      return const [
        SpecialistSnippet(
          id: 'spec_1',
          name: 'Dr. Mona El-Sayed',
          title: 'Senior Speech-Language Pathologist',
          specialty: 'Speech & Communication',
          rating: 4.9,
          reviewCount: 128,
          feeEgp: 650,
          clinicLocation: 'Zamalek & Telehealth',
          nextAvailable: 'Tomorrow, 11:00 AM',
          avatarInitials: 'ME',
        ),
        SpecialistSnippet(
          id: 'spec_2',
          name: 'Dr. Tarek Mansour',
          title: 'Child Behavioral Psychologist',
          specialty: 'Behavior & Sensory',
          rating: 4.85,
          reviewCount: 94,
          feeEgp: 750,
          clinicLocation: 'Maadi Center & Telehealth',
          nextAvailable: 'Monday, 2:30 PM',
          avatarInitials: 'TM',
        ),
      ];
    }

    return rows.take(2).map((r) {
      return SpecialistSnippet(
        id: r['id'] as String,
        name: r['name'] as String,
        title: r['title'] as String,
        specialty: r['specialty'] as String,
        rating: (r['rating'] as num).toDouble(),
        reviewCount: r['reviewCount'] as int,
        feeEgp: r['feeEgp'] as int,
        clinicLocation: r['clinicLocation'] as String,
        nextAvailable: r['nextAvailable'] as String,
        isVerified: r['isVerified'] as bool? ?? true,
        avatarInitials: r['avatarInitials'] as String? ?? 'MD',
      );
    }).toList();
  }

  ArticleSnippet _loadArticle() {
    final rows = _db.all('articles');
    if (rows.isNotEmpty) {
      final first = rows.first;
      return ArticleSnippet(
        id: first['id'] as String,
        title: first['title'] as String,
        category: first['category'] as String,
        readTimeMinutes: first['readTimeMinutes'] as int? ?? 5,
        snippet: first['summary'] as String? ?? 'Evidence-based developmental guidance for early childhood.',
      );
    }

    return const ArticleSnippet(
      id: 'art_1',
      title: 'Supporting Early Language Growth at Home',
      category: 'Speech & Language',
      readTimeMinutes: 4,
      snippet: 'Simple everyday strategies to build joint attention and conversational turns with your toddler.',
    );
  }
}
