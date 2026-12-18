import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import 'package:mommies_groub/core/network/ai_dio_client.dart';
import 'package:mommies_groub/core/network/auth_interceptor.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/features/ai_assistant/data/datasources/dio_ai_assistant_remote_data_source.dart';
import 'package:mommies_groub/features/ai_assistant/domain/entities/ai_chat_entities.dart';
import 'package:mommies_groub/features/ai_assistant/domain/services/emergency_keyword_detector.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

ResponseBody _utf8JsonResponse(Map<String, dynamic> body, int statusCode) =>
    ResponseBody.fromBytes(
      Uint8List.fromList(utf8.encode(jsonEncode(body))),
      statusCode,
      headers: {
        // FastAPI omits "; charset=utf-8" in production; ResponseType.bytes ensures clean UTF-8 decoding.
        Headers.contentTypeHeader: ['application/json'],
      },
    );

void main() {
  late MockHttpClientAdapter adapter;
  late AiDioClient client;
  late DioAiAssistantRemoteDataSource dataSource;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
  });

  setUp(() {
    adapter = MockHttpClientAdapter();
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://ai.example.test',
        responseType: ResponseType.bytes,
      ),
    )..httpClientAdapter = adapter;
    client = AiDioClient(dio: dio);
    dataSource = DioAiAssistantRemoteDataSource(client);
  });

  test('AiDioClient default config uses 75s timeouts and no AuthInterceptor', () {
    final defaultClient = AiDioClient(baseUrl: 'https://ai.example.test');
    expect(defaultClient.dio.options.receiveTimeout, const Duration(seconds: 75));
    expect(defaultClient.dio.options.sendTimeout, const Duration(seconds: 75));
    expect(
      defaultClient.dio.interceptors.any((i) => i is AuthInterceptor),
      isFalse,
    );
  });

  test('first turn omits conversation_id/client_history, clamps age, and respects extra=forbid',
      () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _utf8JsonResponse({
        'reply': 'Guidance reply',
        'conversation_id': '8a4f9f8c-3c20-4b9a-9b30-7f5e0c1b1234',
        'detected_language': 'en',
        'sources': [],
        'safety_status': 'normal',
        'triage_level': 'green',
        'triage_reason': 'Normal range',
        'show_triage_banner': true,
        'monitoring_tasks': [],
        'recommended_specialists': [],
        'follow_up_questions': [],
        'new_observations': [],
        'emergency': null,
        'disclaimer': 'Disclaimer',
      }, 200);
    });

    await dataSource.sendMessage(
      text: '  My child says 3 words  ',
      context: const ChildContext(
        childId: 'child-1',
        childName: 'Adam',
        ageBand: AgeBand.toddler,
        milestonesAchievedCount: 2,
        observationsCount: 1,
        ageMonths: 110, // should clamp to 96
        gender: 'other', // should be omitted strictly
        milestonesAchieved: ['Walks alone', '  '],
        observations: ['Loves cars'],
      ),
      conversationId: '', // empty string must NOT be sent
      history: const [],
    );

    final sent = captured?.data as Map<String, dynamic>;
    expect(captured?.method, 'POST');
    expect(captured?.path, '/chat');
    expect(sent['message'], 'My child says 3 words');
    expect(sent.containsKey('conversation_id'), isFalse);
    expect(sent.containsKey('client_history'), isFalse);
    expect(sent['child_age_months'], 96);

    final profile = sent['child_profile'] as Map<String, dynamic>;
    expect(profile.keys.toSet(), {
      'name',
      'age_months',
      'milestones_achieved',
      'milestones_not_yet',
      'observations',
      'assessment_results',
    });
    expect(profile['age_months'], 96);
    expect(profile.containsKey('gender'), isFalse);
    expect(profile['milestones_achieved'], ['Walks alone']);
  });

  test('follow-up turn sends conversation_id and caps sanitized client_history at 30 turns',
      () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _utf8JsonResponse({
        'reply': 'Follow-up reply',
        'conversation_id': '8a4f9f8c-3c20-4b9a-9b30-7f5e0c1b1234',
        'detected_language': 'en',
        'sources': [],
        'safety_status': 'normal',
        'triage_level': 'green',
        'triage_reason': null,
        'show_triage_banner': false,
        'monitoring_tasks': [],
        'recommended_specialists': [],
        'follow_up_questions': [],
        'new_observations': [],
        'emergency': null,
        'disclaimer': 'Disclaimer',
      }, 200);
    });

    final longHistory = [
      ChatMessage(
        id: 'msg_welcome',
        text: 'Welcome!',
        isUser: false,
        timestamp: DateTime.now(),
      ),
      for (var i = 1; i <= 35; i++)
        ChatMessage(
          id: 'm_$i',
          text: i.isOdd ? 'Question $i' : 'Answer $i',
          isUser: i.isOdd,
          timestamp: DateTime.now(),
        ),
    ];

    await dataSource.sendMessage(
      text: 'Next question?',
      context: const ChildContext(
        childId: 'c1',
        childName: 'Adam',
        ageBand: AgeBand.toddler,
        milestonesAchievedCount: 0,
        observationsCount: 0,
        ageMonths: 24,
        gender: 'male',
      ),
      conversationId: '8a4f9f8c-3c20-4b9a-9b30-7f5e0c1b1234',
      history: longHistory,
    );

    final sent = captured?.data as Map<String, dynamic>;
    expect(sent['conversation_id'], '8a4f9f8c-3c20-4b9a-9b30-7f5e0c1b1234');
    final profile = sent['child_profile'] as Map<String, dynamic>;
    expect(profile['gender'], 'male');

    final sentHistory = sent['client_history'] as List<Map<String, String>>;
    expect(sentHistory.length, 30);
    expect(sentHistory.first['content'], 'Answer 6');
    expect(sentHistory.last['content'], 'Question 35');
    expect(
      sentHistory.every((m) => m['role'] == 'user' || m['role'] == 'assistant'),
      isTrue,
    );
  });

  test('parses English Red Triage payload with sources, tasks, specialists & follow-ups',
      () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _utf8JsonResponse({
        'reply': 'When a child stops using words they previously said, consult a specialist [1].',
        'conversation_id': '8a4f9f8c-3c20-4b9a-9b30-7f5e0c1b1234',
        'detected_language': 'en',
        'sources': [
          {
            'title': 'Developmental Regression',
            'organization': 'CDC',
            'url': 'https://www.cdc.gov/act-early',
            'section': 'Loss of Skills',
          },
        ],
        'safety_status': 'caution',
        'triage_level': 'red',
        'triage_reason': 'Skill regression warrants prompt evaluation.',
        'show_triage_banner': true,
        'monitoring_tasks': [
          {
            'title': 'Log communication attempts',
            'description': 'Write down sounds and words daily.',
            'frequency': 'Daily',
            'duration_days': 7,
          },
        ],
        'recommended_specialists': [
          {
            'id': 'sp-01',
            'name': 'Dr. Nadia Mansour',
            'specialty': 'developmental_pediatrician',
            'specialty_label': 'Developmental Pediatrician',
            'languages': ['ar', 'en'],
            'fee_egp': 650,
            'rating': 4.9,
            'years_experience': 14,
            'next_available': '2026-11-24T10:00:00',
            'session_formats': ['video', 'clinic'],
            'city': 'Cairo',
            'verified': true,
          },
        ],
        'follow_up_questions': [
          'How should I prepare for the visit?',
        ],
        'new_observations': [
          'Stopped saying words previously used',
        ],
        'emergency': null,
        'disclaimer': 'Automated AI guidance — not a diagnosis.',
      }, 200);
    });

    final msg = await dataSource.sendMessage(
      text: 'He lost words he used to say',
      context: const ChildContext(
        childId: 'c1',
        childName: 'Liam',
        ageBand: AgeBand.toddler,
        milestonesAchievedCount: 0,
        observationsCount: 0,
      ),
    );

    expect(msg.triageLevel, TriageLevel.red);
    expect(msg.showTriageBanner, isTrue);
    expect(msg.isRtl, isFalse);
    expect(msg.sources.first.organization, 'CDC');
    expect(msg.monitoringTasks.first.title, 'Log communication attempts');
    expect(msg.monitoringPlan?.taskTitle, 'Log communication attempts');
    expect(msg.specialists.first.name, 'Dr. Nadia Mansour');
    expect(msg.specialists.first.feeEgp, 650);
    expect(msg.specialists.first.clinicLocation, 'Cairo & Telehealth');
    expect(msg.followUpQuestions, ['How should I prepare for the visit?']);
    expect(msg.newObservations, ['Stopped saying words previously used']);
    expect(msg.disclaimer, 'Automated AI guidance — not a diagnosis.');
  });

  test('decodes Arabic UTF-8 greeting cleanly without charset header and marks RTL',
      () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _utf8JsonResponse({
        'reply': 'أهلاً بكِ في مايند بلوم! إزاي أقدر أساعدك النهاردة؟',
        'conversation_id': '11111111-2222-3333-4444-555555555555',
        'detected_language': 'ar',
        'sources': [],
        'safety_status': 'normal',
        'triage_level': 'green',
        'triage_reason': null,
        'show_triage_banner': false,
        'monitoring_tasks': [],
        'recommended_specialists': [],
        'follow_up_questions': [],
        'new_observations': [],
        'emergency': null,
        'disclaimer': 'ده توجيه مبدئي آلي.',
      }, 200);
    });

    final msg = await dataSource.sendMessage(
      text: 'أهلاً',
      context: const ChildContext(
        childId: 'c1',
        childName: 'يوسف',
        ageBand: AgeBand.toddler,
        milestonesAchievedCount: 0,
        observationsCount: 0,
      ),
    );

    expect(msg.isRtl, isTrue);
    expect(msg.showTriageBanner, isFalse);
    expect(msg.text, contains('أهلاً بكِ في مايند بلوم'));
    expect(msg.disclaimer, 'ده توجيه مبدئي آلي.');
  });

  test('parses Arabic Emergency payload and triggers EmergencyScenario.choking',
      () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _utf8JsonResponse({
        'reply': 'اتصل بـ 123 فورًا',
        'conversation_id': '3c1b2e4a-9d6f-4c11-a222-112233445566',
        'detected_language': 'ar',
        'sources': [],
        'safety_status': 'urgent',
        'triage_level': 'emergency',
        'triage_reason': null,
        'show_triage_banner': true,
        'monitoring_tasks': [],
        'recommended_specialists': [],
        'follow_up_questions': [],
        'new_observations': [],
        'emergency': {
          'emergency_type': 'choking',
          'emergency_number': '123',
          'title': '⚠️ حالة طارئة محتملة',
          'message': 'اتصل بالإسعاف فورًا على 123',
          'first_aid_steps': [
            'اضرب 5 ضربات بين لوحي الكتف',
            'اعمل 5 ضغطات على الصدر',
          ],
        },
        'disclaimer': 'توجيه طارئ',
      }, 200);
    });

    final msg = await dataSource.sendMessage(
      text: 'طفلي بيتخنق',
      context: const ChildContext(
        childId: 'c1',
        childName: 'يوسف',
        ageBand: AgeBand.toddler,
        milestonesAchievedCount: 0,
        observationsCount: 0,
      ),
    );

    expect(msg.isEmergency, isTrue);
    expect(msg.triageLevel, isNull);
    expect(msg.emergencyInfo?.emergencyNumber, '123');
    expect(msg.emergencyInfo?.scenario, EmergencyScenario.choking);
    expect(msg.emergencyInfo?.firstAidSteps.length, 2);
  });

  test('clearConversation calls DELETE /chat/{id} and handles 204', () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return ResponseBody.fromString('', 204);
    });

    await dataSource.clearConversation('8a4f9f8c-3c20-4b9a-9b30-7f5e0c1b1234');

    expect(captured?.method, 'DELETE');
    expect(captured?.path, '/chat/8a4f9f8c-3c20-4b9a-9b30-7f5e0c1b1234');
  });

  test('maps FastAPI 422, 504, and receiveTimeout cleanly', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _utf8JsonResponse({
        'detail': [
          {
            'loc': ['body', 'child_age_months'],
            'msg': 'Input should be less than or equal to 96',
            'type': 'less_than_equal',
          },
        ],
      }, 422);
    });

    await expectLater(
      () => dataSource.sendMessage(
        text: 'Hello',
        context: const ChildContext(
          childId: 'c1',
          childName: 'Adam',
          ageBand: AgeBand.toddler,
          milestonesAchievedCount: 0,
          observationsCount: 0,
        ),
      ),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.message,
          'message',
          'Input should be less than or equal to 96',
        ),
      ),
    );

    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _utf8JsonResponse({
        'detail': 'The AI provider timed out while generating a response.',
      }, 504);
    });

    await expectLater(
      () => dataSource.sendMessage(
        text: 'Hello',
        context: const ChildContext(
          childId: 'c1',
          childName: 'Adam',
          ageBand: AgeBand.toddler,
          milestonesAchievedCount: 0,
          observationsCount: 0,
        ),
      ),
      throwsA(isA<ServerException>()),
    );

    when(() => adapter.fetch(any(), any(), any())).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/chat'),
        type: DioExceptionType.receiveTimeout,
      ),
    );

    await expectLater(
      () => dataSource.sendMessage(
        text: 'Hello',
        context: const ChildContext(
          childId: 'c1',
          childName: 'Adam',
          ageBand: AgeBand.toddler,
          milestonesAchievedCount: 0,
          observationsCount: 0,
        ),
      ),
      throwsA(isA<ServerException>()),
    );
  });
}
