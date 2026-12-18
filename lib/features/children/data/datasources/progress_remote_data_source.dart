import '../../../../core/mock/mock_database.dart';
import '../../../../core/mock/mock_latency.dart';
import '../models/timeline_event_model.dart';

abstract interface class ProgressRemoteDataSource {
  Future<List<TimelineEventModel>> fetchEvents(String childId);
  Future<TimelineEventModel> recordEvent(TimelineEventModel model);
}

class MockProgressRemoteDataSource implements ProgressRemoteDataSource {
  MockProgressRemoteDataSource(this._db, this._latency);

  final MockDatabase _db;
  final MockLatency _latency;
  static const _table = 'timeline_events';

  @override
  Future<List<TimelineEventModel>> fetchEvents(String childId) async {
    await _latency();
    final rows = _db.where(_table, (r) => r['childId'] == childId)
      ..sort((a, b) => (b['timestamp'] as String).compareTo(a['timestamp'] as String));
    return rows.map(TimelineEventModel.fromJson).toList();
  }

  @override
  Future<TimelineEventModel> recordEvent(TimelineEventModel model) async {
    await _latency();
    final row = await _db.insert(_table, model.toJson());
    return TimelineEventModel.fromJson(row);
  }
}
