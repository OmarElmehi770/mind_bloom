import '../../../../core/result/result.dart';
import '../../domain/entities/milestone.dart';
import '../../domain/repositories/milestones_repository.dart';
import '../datasources/milestones_remote_data_source.dart';

class MilestonesRepositoryImpl implements MilestonesRepository {
  const MilestonesRepositoryImpl(this._remote);

  final MilestonesRemoteDataSource _remote;

  @override
  Future<Result<List<Milestone>>> getMilestonesForChild(String childId) => guard(() async {
        final models = await _remote.fetchMilestonesForChild(childId);
        return models.map((m) => m.toEntity(childId)).toList();
      });

  @override
  Future<Result<Milestone>> toggleMilestone({
    required String milestoneId,
    required String childId,
    required bool completed,
  }) =>
      guard(() async {
        final model = await _remote.toggleMilestoneCompletion(milestoneId, childId, completed);
        return model.toEntity(childId);
      });
}
