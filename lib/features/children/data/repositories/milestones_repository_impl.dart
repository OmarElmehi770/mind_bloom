import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/utils/app_types.dart';
import '../../domain/entities/milestone.dart';
import '../../domain/repositories/milestones_repository.dart';
import '../datasources/milestones_remote_data_source.dart';
import '../models/milestone_model.dart';

class MilestonesRepositoryImpl implements MilestonesRepository {
  const MilestonesRepositoryImpl(this._remote, this._storage);

  final MilestonesRemoteDataSource _remote;
  final LocalStorageService _storage;

  @override
  Future<List<Milestone>> getMilestonesForChild(String childId) async {
    try {
      final models = await _remote.fetchMilestonesForChild(childId);
      await _storage.saveMilestones(
        childId,
        models.map((m) => m.toJson()).toList(),
      );
      return models.map((m) => m.toEntity(childId)).toList();
    } catch (_) {
      final cached = _storage.getMilestones(childId);
      if (cached != null) {
        return cached
            .map((j) => MilestoneModel.fromJson(j, childId: childId))
            .map((m) => m.toEntity(childId))
            .toList();
      }
      rethrow;
    }
  }

  @override
  Future<Milestone> toggleMilestone({
    required String milestoneId,
    required String childId,
    required bool completed,
  }) async {
    MilestoneModel? serverModel;
    try {
      serverModel = await _remote.toggleMilestoneCompletion(
        milestoneId,
        childId,
        completed,
      );
    } catch (e) {
      if (!isNetworkError(e)) rethrow;
    }

    final cached = _storage.getMilestones(childId);
    if (cached != null) {
      final index = cached.indexWhere((m) => m['id'] == milestoneId);
      if (index >= 0) {
        final existing = Map<String, dynamic>.from(cached[index]);
        final completedIds =
            (existing['completedChildIds'] as List<dynamic>?)
                ?.cast<String>()
                .toList() ??
            <String>[];
        if (completed && !completedIds.contains(childId)) {
          completedIds.add(childId);
        } else if (!completed) {
          completedIds.remove(childId);
        }
        existing['completedChildIds'] = completedIds;
        existing['achieved'] = serverModel?.achieved ?? completed;
        if (completed) {
          existing['completedAt'] =
              (serverModel?.completedAt ?? DateTime.now().toUtc())
                  .toIso8601String();
        } else {
          existing.remove('completedAt');
        }
        if (serverModel?.childMilestoneId != null) {
          existing['childMilestoneId'] = serverModel!.childMilestoneId;
        }
        if (serverModel?.notes != null) {
          existing['notes'] = serverModel!.notes;
        }
        cached[index] = existing;
        await _storage.saveMilestones(childId, cached);
        return MilestoneModel.fromJson(
          existing,
          childId: childId,
        ).toEntity(childId);
      }
    }

    if (serverModel != null) {
      return serverModel.toEntity(childId);
    }

    throw Exception('Unable to update milestone offline.');
  }
}
