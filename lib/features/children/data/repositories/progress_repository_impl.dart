import '../../../../core/result/result.dart';
import '../../domain/entities/timeline_event.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/progress_remote_data_source.dart';
import '../models/timeline_event_model.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  const ProgressRepositoryImpl(this._remote);

  final ProgressRemoteDataSource _remote;

  @override
  Future<Result<List<TimelineEvent>>> getTimelineEventsForChild(String childId) => guard(() async {
        final models = await _remote.fetchEvents(childId);
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<Result<TimelineEvent>> recordEvent(TimelineEvent event) => guard(() async {
        final model = TimelineEventModel.fromEntity(event);
        final created = await _remote.recordEvent(model);
        return created.toEntity();
      });
}
