import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/domain/semantic_types.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/ai_dio_client.dart';
import '../../domain/entities/ai_chat_entities.dart';
import 'ai_assistant_remote_data_source.dart';

/// Real REST implementation of [AiAssistantRemoteDataSource] wired to the
/// MindBloom AI FastAPI service (`/chat`, `DELETE /chat/{conversation_id}`).
class DioAiAssistantRemoteDataSource implements AiAssistantRemoteDataSource {
  const DioAiAssistantRemoteDataSource(
    this._client, {
    this.uuid = const Uuid(),
  });

  final AiDioClient _client;
  final Uuid uuid;

  @override
  Future<ChatMessage> sendMessage({
    required String text,
    required ChildContext context,
    String? conversationId,
    List<ChatMessage> history = const [],
  }) async {
    final trimmedMessage = text.trim();
    if (trimmedMessage.isEmpty) {
      throw const ValidationException('Message cannot be empty.');
    }
    final safeMessage = trimmedMessage.length > 4000
        ? trimmedMessage.substring(0, 4000)
        : trimmedMessage;

    final safeHistory = _buildClientHistory(history);
    final safeProfile = _buildChildProfile(context);
    final clampedAge = context.ageMonths?.clamp(0, 96);
    final cleanConversationId = conversationId?.trim();

    final payload = <String, dynamic>{
      'message': safeMessage,
      if (cleanConversationId != null && cleanConversationId.isNotEmpty)
        'conversation_id': cleanConversationId,
      'child_age_months': ?clampedAge,
      if (safeProfile.isNotEmpty) 'child_profile': safeProfile,
      if (safeHistory.isNotEmpty) 'client_history': safeHistory,
    };

    try {
      final response = await _client.dio.post<dynamic>(
        '/chat',
        data: payload,
      );
      final json = _decodeJsonMap(response.data);
      if (json == null) {
        throw const ServerException('Unexpected response format from Bloom AI.');
      }
      return _parseChatResponse(json);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  @override
  Future<void> clearConversation(String conversationId) async {
    final trimmedId = conversationId.trim();
    if (trimmedId.isEmpty) return;

    try {
      final response = await _client.dio.delete<dynamic>(
        '/chat/$trimmedId',
        options: Options(
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
        ),
      );
      final code = response.statusCode ?? 200;
      if (code != 204 && code != 200) {
        throw ServerException('Failed to reset chat session (HTTP $code).');
      }
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Map<String, dynamic> _buildChildProfile(ChildContext context) {
    final name = context.childName.trim();
    final ageMonths = context.ageMonths?.clamp(0, 96);
    final gender = context.gender?.trim().toLowerCase();

    return <String, dynamic>{
      if (name.isNotEmpty)
        'name': name.length > 60 ? name.substring(0, 60) : name,
      'age_months': ?ageMonths,
      if (gender == 'male' || gender == 'female') 'gender': gender,
      'milestones_achieved': _cleanStringList(context.milestonesAchieved, 40),
      'milestones_not_yet': _cleanStringList(context.milestonesNotYet, 40),
      'observations': _cleanStringList(context.observations, 20),
      'assessment_results': _cleanStringList(context.assessmentResults, 20),
    };
  }

  List<String> _cleanStringList(List<String> items, int maxItems) {
    final cleaned = items
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .take(maxItems)
        .toList();
    return cleaned;
  }

  List<Map<String, String>> _buildClientHistory(List<ChatMessage> history) {
    final turns = <Map<String, String>>[];
    for (final msg in history) {
      if (msg.id == 'msg_welcome') continue;
      final content = msg.text.trim();
      if (content.isEmpty) continue;
      turns.add({
        'role': msg.isUser ? 'user' : 'assistant',
        'content': content.length > 12000 ? content.substring(0, 12000) : content,
      });
    }
    if (turns.length > 30) {
      return turns.sublist(turns.length - 30);
    }
    return turns;
  }

  ChatMessage _parseChatResponse(Map<String, dynamic> json) {
    final rawTriage = (json['triage_level'] as String?)?.trim().toLowerCase();
    final rawEmergency = json['emergency'];
    final emergencyInfo = rawEmergency is Map
        ? _parseEmergencyInfo(Map<String, dynamic>.from(rawEmergency))
        : null;
    final isEmergency = rawTriage == 'emergency' || emergencyInfo != null;

    final TriageLevel? triageLevel = switch (rawTriage) {
      'green' => TriageLevel.green,
      'orange' => TriageLevel.orange,
      'red' => TriageLevel.red,
      _ => null,
    };

    final sources = _parseSources(json['sources']);
    final tasks = _parseMonitoringTasks(json['monitoring_tasks']);
    final specialists = _parseSpecialists(json['recommended_specialists']);
    final followUpQuestions = _parseStringList(json['follow_up_questions']);
    final newObservations = _parseStringList(json['new_observations']);

    final MonitoringPlanSnippet? monitoringPlan = tasks.isNotEmpty
        ? MonitoringPlanSnippet(
            planTitle: tasks.length == 1
                ? tasks.first.title
                : 'Bloom AI Monitoring Plan (${tasks.length} tasks)',
            taskTitle: tasks.first.title,
            gameTitle: tasks.first.frequency != null
                ? '${tasks.first.frequency} Check-in'
                : 'Daily Observation Check-in',
            scheduledDate: DateTime.now().add(const Duration(hours: 4)),
          )
        : null;

    return ChatMessage(
      id: 'msg_${uuid.v4().substring(0, 8)}',
      text: (json['reply'] as String?) ?? '',
      isUser: false,
      timestamp: DateTime.now(),
      triageLevel: isEmergency ? null : triageLevel,
      monitoringPlan: monitoringPlan,
      specialists: specialists,
      isEmergency: isEmergency,
      conversationId: json['conversation_id'] as String?,
      detectedLanguage: (json['detected_language'] as String?)?.trim().toLowerCase(),
      sources: sources,
      safetyStatus: json['safety_status'] as String?,
      triageReason: json['triage_reason'] as String?,
      showTriageBanner: (json['show_triage_banner'] as bool?) ?? false,
      monitoringTasks: tasks,
      followUpQuestions: followUpQuestions,
      newObservations: newObservations,
      emergencyInfo: emergencyInfo,
      disclaimer: json['disclaimer'] as String?,
    );
  }

  List<AiSourceReference> _parseSources(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<Map>().map((item) {
      final map = Map<String, dynamic>.from(item);
      return AiSourceReference(
        title: (map['title'] as String?) ?? 'Reference',
        organization: (map['organization'] as String?) ?? '',
        url: (map['url'] as String?) ?? '',
        section: map['section'] as String?,
      );
    }).toList();
  }

  List<AiMonitoringTask> _parseMonitoringTasks(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<Map>().map((item) {
      final map = Map<String, dynamic>.from(item);
      return AiMonitoringTask(
        title: (map['title'] as String?) ?? 'Observation Task',
        description: (map['description'] as String?) ?? '',
        frequency: map['frequency'] as String?,
        durationDays: (map['duration_days'] as num?)?.toInt(),
      );
    }).toList();
  }

  List<SpecialistSnippet> _parseSpecialists(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<Map>().map((item) {
      final map = Map<String, dynamic>.from(item);
      final name = (map['name'] as String?) ?? 'Specialist';
      final specialtyLabel = (map['specialty_label'] as String?) ??
          (map['specialty'] as String?) ??
          'Developmental Specialist';
      final city = (map['city'] as String?)?.trim() ?? '';
      final formats = _parseStringList(map['session_formats']);
      final hasVideo = formats.contains('video') || formats.contains('telehealth');
      final location = city.isNotEmpty
          ? (hasVideo ? '$city & Telehealth' : city)
          : (hasVideo ? 'Telehealth' : 'Clinic');

      return SpecialistSnippet(
        id: (map['id'] as String?) ?? '',
        name: name,
        title: specialtyLabel,
        specialty: (map['specialty'] as String?) ?? specialtyLabel,
        rating: (map['rating'] as num?)?.toDouble() ?? 4.9,
        reviewCount: (map['review_count'] as num?)?.toInt() ?? 0,
        feeEgp: (map['fee_egp'] as num?)?.toInt() ?? 0,
        clinicLocation: location,
        nextAvailable: (map['next_available'] as String?) ?? 'Available soon',
        isVerified: (map['verified'] as bool?) ?? true,
        avatarInitials: _initialsFromName(name),
        yearsExperience: (map['years_experience'] as num?)?.toInt(),
        city: city.isEmpty ? null : city,
        languages: _parseStringList(map['languages']),
        sessionFormats: formats,
      );
    }).toList();
  }

  static String _initialsFromName(String fullName) {
    final parts = fullName
        .replaceFirst(RegExp(r'^Dr\.?\s*', caseSensitive: false), '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'SP';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AiEmergencyInfo _parseEmergencyInfo(Map<String, dynamic> map) {
    return AiEmergencyInfo(
      emergencyType: (map['emergency_type'] as String?) ?? 'general',
      emergencyNumber: (map['emergency_number'] as String?) ?? '123',
      title: (map['title'] as String?) ?? 'Medical Emergency',
      message: (map['message'] as String?) ??
          'Call 123 immediately or go to the nearest emergency department.',
      firstAidSteps: _parseStringList(map['first_aid_steps']),
    );
  }

  List<String> _parseStringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<String>().toList();
  }

  Map<String, dynamic>? _decodeJsonMap(dynamic raw) {
    try {
      if (raw is Map<String, dynamic>) return raw;
      if (raw is Map) return Map<String, dynamic>.from(raw);
      if (raw is List<int>) {
        if (raw.isEmpty) return null;
        final text = utf8.decode(raw, allowMalformed: true);
        final decoded = jsonDecode(text);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      }
      if (raw is String && raw.trim().isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return null;
  }

  Exception _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ServerException(
          'Bloom AI timed out while responding. Please try again.',
        );
      case DioExceptionType.connectionError:
        return const ServerException(
          'Cannot reach Bloom AI right now. Please check your connection and try again.',
        );
      case DioExceptionType.cancel:
        return const ServerException('Request was cancelled. Please try again.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }

    final statusCode = e.response?.statusCode;
    final detail = _extractDetail(_decodeJsonMap(e.response?.data));

    if (statusCode == 400 || statusCode == 422) {
      return ValidationException(
        detail ?? 'Invalid request data. Please check your message and try again.',
      );
    }
    if (statusCode == 504) {
      return ServerException(
        detail ?? 'Bloom AI timed out while generating a response. Please try again.',
      );
    }
    if (statusCode == 503) {
      return ServerException(
        detail ?? 'Bloom AI is temporarily unavailable. Please try again later.',
      );
    }
    if (statusCode == 502) {
      return ServerException(
        detail ?? 'The AI provider could not complete the request. Please try again.',
      );
    }
    return ServerException(
      detail ?? "We couldn't reach Bloom AI right now. Please try again.",
    );
  }

  String? _extractDetail(Map<String, dynamic>? body) {
    if (body == null) return null;
    final detail = body['detail'];
    if (detail is String && detail.trim().isNotEmpty) {
      return detail.trim();
    }
    if (detail is List && detail.isNotEmpty) {
      final first = detail.first;
      if (first is Map && first['msg'] is String) {
        final msg = (first['msg'] as String).trim();
        if (msg.isNotEmpty) return msg;
      }
    }
    return null;
  }
}
