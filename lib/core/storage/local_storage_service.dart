import 'dart:convert';

import 'package:hive/hive.dart';

/// Simple Hive-backed local database for offline caching and local persistence.
///
/// Stores JSON strings inside plain `Box<String>` boxes so no code generation
/// or TypeAdapters are needed.
class LocalStorageService {
  static const String authBoxName = 'auth_box';
  static const String childrenBoxName = 'children_box';
  static const String milestonesBoxName = 'milestones_box';
  static const String observationsBoxName = 'observations_box';
  static const String calendarBoxName = 'calendar_box';
  static const String aiChatBoxName = 'ai_chat_box';

  static const String _userKey = 'current_user';
  static const String _calendarEventsKey = 'events';

  late Box<String> _authBox;
  late Box<String> _childrenBox;
  late Box<String> _milestonesBox;
  late Box<String> _observationsBox;
  late Box<String> _calendarBox;
  late Box<String> _aiChatBox;

  Future<Box<String>> _openBox(String name) async {
    if (Hive.isBoxOpen(name)) {
      return Hive.box<String>(name);
    }
    return Hive.openBox<String>(name);
  }

  /// Opens all Hive boxes used by MindBloom.
  Future<void> init() async {
    _authBox = await _openBox(authBoxName);
    _childrenBox = await _openBox(childrenBoxName);
    _milestonesBox = await _openBox(milestonesBoxName);
    _observationsBox = await _openBox(observationsBoxName);
    _calendarBox = await _openBox(calendarBoxName);
    _aiChatBox = await _openBox(aiChatBoxName);
  }

  // ---------------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------------

  Future<void> saveUser(Map<String, dynamic> json) =>
      _authBox.put(_userKey, jsonEncode(json));

  Map<String, dynamic>? getUser() {
    final raw = _authBox.get(_userKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
  }

  Future<void> clearUser() => _authBox.delete(_userKey);

  // ---------------------------------------------------------------------------
  // Children
  // ---------------------------------------------------------------------------

  Future<void> saveChildren(String parentId, List<Map<String, dynamic>> items) =>
      _childrenBox.put(parentId, jsonEncode(items));

  List<Map<String, dynamic>>? getChildren(String parentId) =>
      _readList(_childrenBox.get(parentId));

  Future<void> removeChildFromAllCaches(String childId) async {
    for (final key in _childrenBox.keys.toList()) {
      final list = _readList(_childrenBox.get(key));
      if (list != null) {
        list.removeWhere((item) => item['id'] == childId);
        await _childrenBox.put(key, jsonEncode(list));
      }
    }
    await _milestonesBox.delete(childId);
    await _observationsBox.delete(childId);
    await _aiChatBox.delete(childId);
    final events = getCalendarEvents()..removeWhere((e) => e['childId'] == childId);
    await saveCalendarEvents(events);
  }

  // ---------------------------------------------------------------------------
  // Milestones
  // ---------------------------------------------------------------------------

  Future<void> saveMilestones(String childId, List<Map<String, dynamic>> items) =>
      _milestonesBox.put(childId, jsonEncode(items));

  List<Map<String, dynamic>>? getMilestones(String childId) =>
      _readList(_milestonesBox.get(childId));

  // ---------------------------------------------------------------------------
  // Observations
  // ---------------------------------------------------------------------------

  Future<void> saveObservations(String childId, List<Map<String, dynamic>> items) =>
      _observationsBox.put(childId, jsonEncode(items));

  List<Map<String, dynamic>>? getObservations(String childId) =>
      _readList(_observationsBox.get(childId));

  Future<void> removeObservationFromAllCaches(String observationId) async {
    for (final key in _observationsBox.keys.toList()) {
      final list = _readList(_observationsBox.get(key));
      if (list != null) {
        final before = list.length;
        list.removeWhere((item) => item['id'] == observationId);
        if (list.length != before) {
          await _observationsBox.put(key, jsonEncode(list));
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Calendar
  // ---------------------------------------------------------------------------

  Future<void> saveCalendarEvents(List<Map<String, dynamic>> items) =>
      _calendarBox.put(_calendarEventsKey, jsonEncode(items));

  List<Map<String, dynamic>> getCalendarEvents() =>
      _readList(_calendarBox.get(_calendarEventsKey)) ?? <Map<String, dynamic>>[];

  // ---------------------------------------------------------------------------
  // AI Chat
  // ---------------------------------------------------------------------------

  Future<void> saveChatHistory(String childId, List<Map<String, dynamic>> items) =>
      _aiChatBox.put(childId, jsonEncode(items));

  List<Map<String, dynamic>> getChatHistory(String childId) =>
      _readList(_aiChatBox.get(childId)) ?? <Map<String, dynamic>>[];

  Future<void> clearChatHistory(String childId) => _aiChatBox.delete(childId);

  // ---------------------------------------------------------------------------
  // Session Clear
  // ---------------------------------------------------------------------------

  Future<void> clearUserData() async {
    await Future.wait([
      _authBox.clear(),
      _childrenBox.clear(),
      _milestonesBox.clear(),
      _observationsBox.clear(),
      _calendarBox.clear(),
      _aiChatBox.clear(),
    ]);
  }

  List<Map<String, dynamic>>? _readList(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! List) return null;
    return decoded
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
