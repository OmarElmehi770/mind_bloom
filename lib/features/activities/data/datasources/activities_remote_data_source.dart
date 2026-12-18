import 'package:uuid/uuid.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/mock/mock_database.dart';
import '../../../../core/mock/mock_latency.dart';
import '../../../../core/utils/age_calculator.dart';
import '../models/activity_models.dart';

abstract interface class ActivitiesRemoteDataSource {
  Future<List<ExploreArticleModel>> fetchArticles({AgeBand? ageBand});
  Future<ExploreArticleModel> toggleBookmark(String articleId);
  Future<List<ActivityTaskModel>> fetchTasks(String childId);
  Future<List<ActivityTaskModel>> fetchAllTasks();
  Future<ActivityTaskModel> fetchTaskById(String taskId);
  Future<ActivityTaskModel> markTaskComplete(String taskId);
  Future<void> saveGameScore({
    required String childId,
    required String gameTitle,
    required int score,
    required String description,
  });
}

class MockActivitiesRemoteDataSource implements ActivitiesRemoteDataSource {
  MockActivitiesRemoteDataSource(this._db, this._latency, {this.uuid = const Uuid()});

  final MockDatabase _db;
  final MockLatency _latency;
  final Uuid uuid;

  static const _articlesTable = 'articles';
  static const _tasksTable = 'tasks';
  static const _timelineTable = 'timeline_events';

  @override
  Future<List<ExploreArticleModel>> fetchArticles({AgeBand? ageBand}) async {
    await _latency();
    final rows = _db.all(_articlesTable);
    final models = rows.map(ExploreArticleModel.fromJson).toList();
    if (ageBand != null) {
      return models.where((a) => a.targetAgeBand == ageBand).toList();
    }
    return models;
  }

  @override
  Future<ExploreArticleModel> toggleBookmark(String articleId) async {
    await _latency();
    final row = _db.findById(_articlesTable, articleId);
    if (row == null) throw const NotFoundException('Article not found');
    row['bookmarked'] = !(row['bookmarked'] as bool? ?? false);
    final updated = await _db.update(_articlesTable, row);
    return ExploreArticleModel.fromJson(updated!);
  }

  @override
  Future<List<ActivityTaskModel>> fetchTasks(String childId) async {
    await _latency();
    final rows = _db.where(_tasksTable, (r) => r['childId'] == childId)
      ..sort((a, b) => (a['dueDate'] as String).compareTo(b['dueDate'] as String));
    return rows.map(ActivityTaskModel.fromJson).toList();
  }

  @override
  Future<List<ActivityTaskModel>> fetchAllTasks() async {
    await _latency();
    final rows = List<JsonMap>.from(_db.all(_tasksTable))
      ..sort((a, b) => (a['dueDate'] as String).compareTo(b['dueDate'] as String));
    return rows.map(ActivityTaskModel.fromJson).toList();
  }

  @override
  Future<ActivityTaskModel> fetchTaskById(String taskId) async {
    await _latency();
    final row = _db.findById(_tasksTable, taskId);
    if (row == null) throw const NotFoundException('Task not found');
    return ActivityTaskModel.fromJson(row);
  }

  @override
  Future<ActivityTaskModel> markTaskComplete(String taskId) async {
    await _latency();
    final row = _db.findById(_tasksTable, taskId);
    if (row == null) throw const NotFoundException('Task not found');
    row['isCompleted'] = true;
    final updated = await _db.update(_tasksTable, row);

    // Also automatically log to timeline_events (progress timeline)!
    await _db.insert(_timelineTable, {
      'id': 'te_${uuid.v4()}',
      'childId': row['childId'],
      'type': 'activity',
      'title': 'Completed Task: ${row['title']}',
      'description': 'Completed assigned developmental activity (${row['assignedBy']}).',
      'score': null,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    });

    return ActivityTaskModel.fromJson(updated!);
  }

  @override
  Future<void> saveGameScore({
    required String childId,
    required String gameTitle,
    required int score,
    required String description,
  }) async {
    await _latency();
    await _db.insert(_timelineTable, {
      'id': 'te_${uuid.v4()}',
      'childId': childId,
      'type': 'game',
      'title': gameTitle,
      'description': description,
      'score': score,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
