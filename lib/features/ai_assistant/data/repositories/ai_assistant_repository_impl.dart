import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/mock/mock_database.dart';
import 'package:mommies_groub/core/result/result.dart';
import '../../../children/domain/repositories/milestones_repository.dart';
import '../../../children/domain/repositories/observations_repository.dart';
import '../../domain/entities/ai_chat_entities.dart';
import '../../domain/repositories/ai_assistant_repository.dart';
import '../datasources/ai_assistant_remote_data_source.dart';

class AiAssistantRepositoryImpl implements AiAssistantRepository {
  AiAssistantRepositoryImpl(
    this._dataSource,
    this._db, {
    this.uuid = const Uuid(),
    this.prefs,
    this.milestonesRepository,
    this.observationsRepository,
  });

  final AiAssistantRemoteDataSource _dataSource;
  final MockDatabase _db;
  final Uuid uuid;
  final SharedPreferences? prefs;
  final MilestonesRepository? milestonesRepository;
  final ObservationsRepository? observationsRepository;

  // In-memory per-child conversation history and session IDs
  final Map<String, List<ChatMessage>> _history = {};
  final Map<String, String> _conversationIds = {};

  static String _convPrefKey(String childId) => 'ai_conv_id_$childId';

  String? _getConversationId(String childId) {
    final inMem = _conversationIds[childId];
    if (inMem != null && inMem.isNotEmpty) return inMem;
    final stored = prefs?.getString(_convPrefKey(childId));
    if (stored != null && stored.isNotEmpty) {
      _conversationIds[childId] = stored;
      return stored;
    }
    return null;
  }

  Future<void> _saveConversationId(String childId, String? convId) async {
    if (convId == null || convId.trim().isEmpty) return;
    final clean = convId.trim();
    _conversationIds[childId] = clean;
    await prefs?.setString(_convPrefKey(childId), clean);
  }

  Future<ChildContext> _enrichContext(ChildContext context) async {
    if (context.milestonesAchieved.isNotEmpty ||
        context.observations.isNotEmpty) {
      return context;
    }
    var achieved = context.milestonesAchieved;
    var notYet = context.milestonesNotYet;
    var obsList = context.observations;
    var achievedCount = context.milestonesAchievedCount;
    var obsCount = context.observationsCount;

    if (milestonesRepository != null) {
      try {
        final msRes =
            await milestonesRepository!.getMilestonesForChild(context.childId);
        msRes.when(
          success: (list) {
            final done = <String>[];
            final pending = <String>[];
            for (final m in list) {
              if (m.isCompleted) {
                done.add(m.title);
              } else {
                pending.add(m.title);
              }
            }
            achieved = done.take(40).toList();
            notYet = pending.take(40).toList();
            achievedCount = done.length;
          },
          failure: (_) {},
        );
      } catch (_) {}
    }

    if (observationsRepository != null) {
      try {
        final obsRes = await observationsRepository!
            .getObservationsForChild(context.childId);
        obsRes.when(
          success: (list) {
            obsList = list
                .map((o) => o.note.trim())
                .where((t) => t.isNotEmpty)
                .take(20)
                .toList();
            obsCount = list.length;
          },
          failure: (_) {},
        );
      } catch (_) {}
    }

    return context.copyWith(
      milestonesAchieved: achieved,
      milestonesNotYet: notYet,
      observations: obsList,
      milestonesAchievedCount: achievedCount,
      observationsCount: obsCount,
    );
  }

  @override
  Future<Result<ChatMessage>> sendMessage({
    required String userMessage,
    required ChildContext context,
  }) {
    return guard(() async {
      final priorHistory =
          List<ChatMessage>.from(_history[context.childId] ?? const []);
      final savedConversationId = _getConversationId(context.childId);
      final enrichedContext = await _enrichContext(context);

      // 1. Record user message locally
      final userMsg = ChatMessage(
        id: 'msg_${uuid.v4().substring(0, 8)}',
        text: userMessage,
        isUser: true,
        timestamp: DateTime.now(),
      );
      (_history[context.childId] ??= []).add(userMsg);

      // 2. Dispatch to active data source (Dio FastAPI or Mock engine)
      final aiResponse = await _dataSource.sendMessage(
        text: userMessage,
        context: enrichedContext,
        conversationId: savedConversationId,
        history: priorHistory,
      );

      // 3. Persist conversation_id per child
      await _saveConversationId(context.childId, aiResponse.conversationId);

      // 4. Sync monitoring tasks to local Hybrid Calendar & Tasks
      if (aiResponse.monitoringTasks.isNotEmpty) {
        await _syncAiMonitoringTasks(
          childId: context.childId,
          childName: context.childName,
          tasks: aiResponse.monitoringTasks,
        );
      } else if (aiResponse.triageLevel == TriageLevel.orange &&
          aiResponse.monitoringPlan != null) {
        final plan = aiResponse.monitoringPlan!;
        await scheduleMonitoringPlan(
          childId: context.childId,
          childName: context.childName,
          planTitle: plan.planTitle,
          taskTitle: plan.taskTitle,
          gameTitle: plan.gameTitle,
          scheduledDate: plan.scheduledDate,
        );
      }

      // 5. Record AI message locally
      _history[context.childId]!.add(aiResponse);
      return aiResponse;
    });
  }

  Future<void> _syncAiMonitoringTasks({
    required String childId,
    required String childName,
    required List<AiMonitoringTask> tasks,
  }) async {
    final baseTime = DateTime.now().add(const Duration(hours: 4));
    for (var i = 0; i < tasks.length; i++) {
      final t = tasks[i];
      final startTime = baseTime.add(Duration(days: i));
      final freqSuffix = t.frequency != null ? ' (${t.frequency})' : '';
      final instructions = t.description.trim().isNotEmpty
          ? t.description.trim()
          : 'Structured monitoring task calibrated for $childName$freqSuffix.';

      await _db.insert('tasks', {
        'id': 'tsk_${uuid.v4().substring(0, 8)}',
        'childId': childId,
        'title': t.title,
        'source': 'AI Suggested',
        'assignedBy': 'Bloom AI Assistant',
        'instructions': instructions,
        'category': 'Developmental Monitoring',
        'dueDate': startTime.toIso8601String(),
        'isCompleted': false,
      });

      await _db.insert('calendar_events', {
        'id': 'evt_${uuid.v4().substring(0, 8)}',
        'childId': childId,
        'childName': childName,
        'type': CalendarEntryType.aiTask.name,
        'title': t.title,
        'description': instructions,
        'startTime': startTime.toIso8601String(),
        'endTime': startTime.add(const Duration(minutes: 15)).toIso8601String(),
        'isCompleted': false,
        'isReschedulePending': false,
        'proposedNewTime': null,
        'specialistName': 'Bloom AI Assistant',
        'locationOrMode': t.frequency ?? 'Daily Check-in',
      });
    }

    await _db.insert('observations', {
      'id': 'obs_${uuid.v4().substring(0, 8)}',
      'childId': childId,
      'text':
          'Bloom AI scheduled ${tasks.length} monitoring task(s): ${tasks.map((t) => t.title).join(', ')}',
      'category': 'Communication',
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<Result<List<ChatMessage>>> getHistory(String childId) {
    return guard(() async {
      return List<ChatMessage>.unmodifiable(_history[childId] ?? const []);
    });
  }

  @override
  Future<Result<void>> clearHistory(String childId) {
    return guard(() async {
      final convId = _getConversationId(childId);
      if (convId != null && convId.isNotEmpty) {
        try {
          await _dataSource.clearConversation(convId);
        } catch (_) {
          // Local reset always succeeds even if the network/server is unreachable.
        }
      }
      _history[childId]?.clear();
      _conversationIds.remove(childId);
      await prefs?.remove(_convPrefKey(childId));
    });
  }

  @override
  Future<Result<void>> scheduleMonitoringPlan({
    required String childId,
    required String childName,
    required String planTitle,
    required String taskTitle,
    required String gameTitle,
    required DateTime scheduledDate,
  }) {
    return guard(() async {
      // Add task to tasks table
      final taskId = 'tsk_${uuid.v4().substring(0, 8)}';
      await _db.insert('tasks', {
        'id': taskId,
        'childId': childId,
        'title': taskTitle,
        'source': 'AI Suggested',
        'assignedBy': 'Bloom AI Assistant',
        'instructions':
            'Daily 10-minute structured interaction calibrated for $childName to support developmental tracking.',
        'category': 'Speech & Social',
        'dueDate': scheduledDate.toIso8601String(),
        'isCompleted': false,
      });

      // Add game session to calendar_events table
      final eventId = 'evt_${uuid.v4().substring(0, 8)}';
      await _db.insert('calendar_events', {
        'id': eventId,
        'childId': childId,
        'childName': childName,
        'type': CalendarEntryType.game.name,
        'title': gameTitle,
        'description':
            'Diagnostic play session assigned by Bloom AI as part of "$planTitle".',
        'startTime': scheduledDate.toIso8601String(),
        'endTime': scheduledDate.add(const Duration(minutes: 15)).toIso8601String(),
        'isCompleted': false,
        'isReschedulePending': false,
        'proposedNewTime': null,
        'specialistName': null,
        'locationOrMode': 'In-App Diagnostic Game',
      });

      // Add observation note
      final obsId = 'obs_${uuid.v4().substring(0, 8)}';
      await _db.insert('observations', {
        'id': obsId,
        'childId': childId,
        'text': 'Bloom AI established structured monitoring plan: $planTitle',
        'category': 'Communication',
        'timestamp': DateTime.now().toIso8601String(),
      });
    });
  }
}
