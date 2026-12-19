import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/repositories/milestones_repository.dart';
import 'milestones_state.dart';

class MilestonesCubit extends Cubit<MilestonesState> {
  MilestonesCubit(this._repo) : super(MilestonesInitial());

  final MilestonesRepository _repo;
  final Set<String> _togglingIds = {};

  Future<void> loadMilestones(String childId) async {
    if (state is MilestonesLoading) return;
    emit(MilestonesLoading());
    try {
      final list = await _repo.getMilestonesForChild(childId);
      emit(MilestonesSuccess(milestones: list));
    } catch (e) {
      emit(MilestonesError(message: cleanErrorMessage(e)));
    }
  }

  Future<void> toggleMilestone({
    required String milestoneId,
    required String childId,
    required bool completed,
  }) async {
    if (state is! MilestonesSuccess || _togglingIds.contains(milestoneId)) {
      return;
    }
    _togglingIds.add(milestoneId);

    final current = state as MilestonesSuccess;
    final updatedList = current.milestones.map((m) {
      if (m.id == milestoneId) {
        return m.copyWith(
          isCompleted: completed,
          clearCompletedAt: !completed,
        );
      }
      return m;
    }).toList();
    emit(MilestonesSuccess(milestones: updatedList));

    try {
      final server = await _repo.toggleMilestone(
        milestoneId: milestoneId,
        childId: childId,
        completed: completed,
      );
      final latestList = state is MilestonesSuccess
          ? (state as MilestonesSuccess).milestones
          : updatedList;
      final reconciled = latestList.map((m) {
        if (m.id == milestoneId) {
          return m.copyWith(
            isCompleted: server.isCompleted,
            completedAt: server.completedAt,
            clearCompletedAt: !server.isCompleted,
            childMilestoneId: server.childMilestoneId,
            notes: server.notes ?? m.notes,
          );
        }
        return m;
      }).toList();
      emit(MilestonesSuccess(milestones: reconciled));
    } catch (e) {
      final latestList = state is MilestonesSuccess
          ? (state as MilestonesSuccess).milestones
          : updatedList;
      emit(MilestonesSuccess(
        milestones: latestList,
        errorMessage: cleanErrorMessage(e),
      ));
      try {
        final reloaded = await _repo.getMilestonesForChild(childId);
        emit(MilestonesSuccess(milestones: reloaded));
      } catch (_) {}
    } finally {
      _togglingIds.remove(milestoneId);
    }
  }
}
