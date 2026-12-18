import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:mommies_groub/core/storage/local_storage_service.dart';
import 'package:mommies_groub/core/utils/app_types.dart';
import '../../../calendar/domain/entities/calendar_event.dart';
import '../../../calendar/domain/repositories/calendar_repository.dart';
import '../../../children/domain/repositories/milestones_repository.dart';
import '../../../children/domain/repositories/observations_repository.dart';
import '../../domain/entities/ai_chat_entities.dart';
import '../../domain/repositories/ai_assistant_repository.dart';
import '../datasources/ai_assistant_remote_data_source.dart';

class AiAssistantRepositoryImpl implements AiAssistantRepository {
  AiAssistantRepositoryImpl(
    this._dataSource,
    this._storage, {
    this.uuid = const Uuid(),
    this.prefs,
    this.calendarRepository,
    this.milestonesRepository,
    this.observationsRepository,
  });

  final AiAssistantRemoteDataSource _dataSource;
  final LocalStorageService _storage;
  final Uuid uuid;
  final SharedPreferences? prefs;
  final CalendarRepository? calendarRepository;
  final MilestonesRepository? milestonesRepository;
  final ObservationsRepository? observationsRepository;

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
        final list =
            await milestonesRepository!.getMilestonesForChild(context.childId);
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
      } catch (_) {}
    }

    if (observationsRepository != null) {
      try {
        final list = await observationsRepository!
            .getObservationsForChild(context.childId);
        obsList = list
            .map((o) => o.note.trim())
            .where((t) => t.isNotEmpty)
            .take(20)
            .toList();
        obsCount = list.length;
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
  Future<ChatMessage> sendMessage({
    required String userMessage,
    required ChildContext context,
  }) async {
    final priorHistory = await getHistory(context.childId);
    final savedConversationId = _getConversationId(context.childId);
    final enrichedContext = await _enrichContext(context);

    // 1. Record and persist user message locally
    final userMsg = ChatMessage(
      id: 'msg_${uuid.v4().substring(0, 8)}',
      text: userMessage,
      isUser: true,
      timestamp: DateTime.now(),
    );
    final historyWithUser = [...priorHistory, userMsg];
    await _saveHistory(context.childId, historyWithUser);

    // 2. Dispatch to live FastAPI backend, falling back cleanly when offline
    try {
      final aiResponse = await _dataSource.sendMessage(
        text: userMessage,
        context: enrichedContext,
        conversationId: savedConversationId,
        history: priorHistory,
      );

      // 3. Persist conversation_id per child
      await _saveConversationId(context.childId, aiResponse.conversationId);

      // 4. Sync monitoring tasks to Hive calendar & observations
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

      // 5. Persist AI response locally
      await _saveHistory(context.childId, [...historyWithUser, aiResponse]);
      return aiResponse;
    } catch (e) {
      if (!isNetworkError(e)) rethrow;

      final offlineReply = ChatMessage(
        id: 'msg_${uuid.v4().substring(0, 8)}',
        text:
            'You\'re currently offline, so Bloom AI couldn\'t reach the server right now. Your message was saved locally — please reconnect and try again.\n\nIf this is an urgent medical emergency, call Egypt Ambulance (123) or Police (122) immediately.',
        isUser: false,
        timestamp: DateTime.now(),
        showTriageBanner: false,
      );
      await _saveHistory(context.childId, [...historyWithUser, offlineReply]);
      return offlineReply;
    }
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

      if (calendarRepository != null) {
        await calendarRepository!.scheduleEvent(CalendarEvent(
          id: 'evt_${uuid.v4().substring(0, 8)}',
          childId: childId,
          childName: childName,
          type: CalendarEntryType.aiTask,
          title: t.title,
          description: instructions,
          startTime: startTime,
          endTime: startTime.add(const Duration(minutes: 15)),
          specialistName: 'Bloom AI Assistant',
          locationOrMode: t.frequency ?? 'Daily Check-in',
        ));
      }
    }

    if (observationsRepository != null) {
      try {
        await observationsRepository!.addObservation(
          childId: childId,
          category: 'Language',
          note:
              'Bloom AI scheduled ${tasks.length} monitoring task(s): ${tasks.map((t) => t.title).join(', ')}',
        );
      } catch (_) {}
    }
  }

  @override
  Future<List<ChatMessage>> getHistory(String childId) async {
    final raw = _storage.getChatHistory(childId);
    return raw.map(ChatMessage.fromJson).toList();
  }

  Future<void> _saveHistory(String childId, List<ChatMessage> messages) async {
    await _storage.saveChatHistory(
      childId,
      messages.map((m) => m.toJson()).toList(),
    );
  }

  @override
  Future<void> clearHistory(String childId) async {
    final convId = _getConversationId(childId);
    if (convId != null && convId.isNotEmpty) {
      try {
        await _dataSource.clearConversation(convId);
      } catch (_) {
        // Local reset always succeeds even if the network/server is unreachable.
      }
    }
    await _storage.clearChatHistory(childId);
    _conversationIds.remove(childId);
    await prefs?.remove(_convPrefKey(childId));
  }

  @override
  Future<void> scheduleMonitoringPlan({
    required String childId,
    required String childName,
    required String planTitle,
    required String taskTitle,
    required String gameTitle,
    required DateTime scheduledDate,
  }) async {
    if (calendarRepository != null) {
      await calendarRepository!.scheduleEvent(CalendarEvent(
        id: 'evt_${uuid.v4().substring(0, 8)}',
        childId: childId,
        childName: childName,
        type: CalendarEntryType.game,
        title: gameTitle,
        description:
            'Diagnostic play session assigned by Bloom AI as part of "$planTitle".',
        startTime: scheduledDate,
        endTime: scheduledDate.add(const Duration(minutes: 15)),
        locationOrMode: 'In-App Diagnostic Game',
      ));
    }

    if (observationsRepository != null) {
      try {
        await observationsRepository!.addObservation(
          childId: childId,
          category: 'Language',
          note: 'Bloom AI established structured monitoring plan: $planTitle',
        );
      } catch (_) {}
    }
  }
}
