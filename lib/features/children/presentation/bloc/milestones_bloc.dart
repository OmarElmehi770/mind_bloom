import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/repositories/milestones_repository.dart';
import 'milestones_event.dart';
import 'milestones_state.dart';

class MilestonesBloc extends Bloc<MilestonesEvent, MilestonesState> {
  MilestonesBloc(this._repo) : super(const MilestonesState()) {
    on<MilestonesLoadRequested>(_onLoadRequested);
    on<MilestoneToggled>(_onToggled);
  }

  final MilestonesRepository _repo;

  Future<void> _onLoadRequested(
    MilestonesLoadRequested event,
    Emitter<MilestonesState> emit,
  ) async {
    emit(state.copyWith(status: MilestonesStatus.loading));
    try {
      final list = await _repo.getMilestonesForChild(event.childId);
      emit(MilestonesState(
        status: MilestonesStatus.loaded,
        milestones: list,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MilestonesStatus.failure,
        errorMessage: cleanErrorMessage(e),
      ));
    }
  }

  Future<void> _onToggled(
    MilestoneToggled event,
    Emitter<MilestonesState> emit,
  ) async {
    final updatedList = state.milestones.map((m) {
      if (m.id == event.milestoneId) {
        return m.copyWith(
          isCompleted: event.completed,
          clearCompletedAt: !event.completed,
        );
      }
      return m;
    }).toList();
    emit(state.copyWith(milestones: updatedList));

    try {
      final server = await _repo.toggleMilestone(
        milestoneId: event.milestoneId,
        childId: event.childId,
        completed: event.completed,
      );
      final reconciled = state.milestones.map((m) {
        if (m.id == event.milestoneId) {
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
      emit(state.copyWith(milestones: reconciled));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
      try {
        final list = await _repo.getMilestonesForChild(event.childId);
        emit(MilestonesState(
          status: MilestonesStatus.loaded,
          milestones: list,
        ));
      } catch (_) {}
    }
  }
}
