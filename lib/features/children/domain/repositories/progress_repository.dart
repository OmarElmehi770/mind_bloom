import '../../../../core/result/result.dart';
import '../entities/timeline_event.dart';

abstract interface class ProgressRepository {
  Future<Result<List<TimelineEvent>>> getTimelineEventsForChild(String childId);
  Future<Result<TimelineEvent>> recordEvent(TimelineEvent event);
}
