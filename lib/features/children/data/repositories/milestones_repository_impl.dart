import '../../domain/entities/milestone.dart';
import '../../domain/repositories/milestones_repository.dart';
import '../datasources/milestones_remote_data_source.dart';

class MilestonesRepositoryImpl implements MilestonesRepository {
  const MilestonesRepositoryImpl(this._remote);

  final MilestonesRemoteDataSource _remote;

  @override
  Future<List<Milestone>> getMilestonesForChild(String childId) async {
    final models = await _remote.fetchMilestonesForChild(childId);
    return models.map((m) => m.toEntity(childId)).toList();
  }

  @override
  Future<Milestone> toggleMilestone({
    required String milestoneId,
    required String childId,
    required bool completed,
  }) async {
    final model = await _remote.toggleMilestoneCompletion(milestoneId, childId, completed);
    return model.toEntity(childId);
  }
}
