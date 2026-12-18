import '../entities/milestone.dart';

abstract interface class MilestonesRepository {
  Future<List<Milestone>> getMilestonesForChild(String childId);
  Future<Milestone> toggleMilestone({
    required String milestoneId,
    required String childId,
    required bool completed,
  });
}
