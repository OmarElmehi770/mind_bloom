import '../../../../core/result/result.dart';
import '../entities/milestone.dart';

abstract interface class MilestonesRepository {
  Future<Result<List<Milestone>>> getMilestonesForChild(String childId);
  Future<Result<Milestone>> toggleMilestone({
    required String milestoneId,
    required String childId,
    required bool completed,
  });
}
