import '../models/milestone_model.dart';

abstract interface class MilestonesRemoteDataSource {
  Future<List<MilestoneModel>> fetchCatalog({
    String? domain,
    int? ageMonths,
    String? search,
  });
  Future<List<MilestoneModel>> fetchMilestonesForChild(String childId);
  Future<MilestoneModel> toggleMilestoneCompletion(
    String milestoneId,
    String childId,
    bool completed, {
    String? notes,
  });
}
