import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../../../core/utils/age_calculator.dart';
import '../../domain/entities/milestone.dart';
import '../../domain/repositories/milestones_repository.dart';

enum MilestonesStatus { initial, loading, loaded, failure }

class MilestonesState extends Equatable {
  const MilestonesState({
    this.status = MilestonesStatus.initial,
    this.milestones = const [],
    this.errorMessage,
  });

  final MilestonesStatus status;
  final List<Milestone> milestones;
  final String? errorMessage;

  /// Milestones filtered to a specific age band
  List<Milestone> forAgeBand(AgeBand band) =>
      milestones.where((m) => m.ageBand == band).toList();

  /// Total count for this age band
  int totalForAgeBand(AgeBand band) => forAgeBand(band).length;

  /// Completed count for this age band
  int completedForAgeBand(AgeBand band) =>
      forAgeBand(band).where((m) => m.isCompleted).length;

  /// Completion percentage in [0, 1]
  double progressForAgeBand(AgeBand band) {
    final total = totalForAgeBand(band);
    if (total == 0) return 0.0;
    return completedForAgeBand(band) / total;
  }

  MilestonesState copyWith({
    MilestonesStatus? status,
    List<Milestone>? milestones,
    String? errorMessage,
  }) =>
      MilestonesState(
        status: status ?? this.status,
        milestones: milestones ?? this.milestones,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, milestones, errorMessage];
}

class MilestonesCubit extends Cubit<MilestonesState> {
  MilestonesCubit(this._repo) : super(const MilestonesState());

  final MilestonesRepository _repo;

  Future<void> load(String childId) async {
    emit(state.copyWith(status: MilestonesStatus.loading));
    final result = await _repo.getMilestonesForChild(childId);
    emit(switch (result) {
      Ok(data: final list) => MilestonesState(
          status: MilestonesStatus.loaded,
          milestones: list,
        ),
      Err(:final failure) => state.copyWith(
          status: MilestonesStatus.failure,
          errorMessage: failure.message,
        ),
    });
  }

  Future<void> toggleMilestone({
    required String milestoneId,
    required String childId,
    required bool completed,
  }) async {
    // Optimistic update
    final updatedList = state.milestones.map((m) {
      if (m.id == milestoneId) {
        return m.copyWith(isCompleted: completed, clearCompletedAt: !completed);
      }
      return m;
    }).toList();
    emit(state.copyWith(milestones: updatedList));

    final result = await _repo.toggleMilestone(
      milestoneId: milestoneId,
      childId: childId,
      completed: completed,
    );

    if (result is Ok<Milestone>) {
      final server = result.data;
      final reconciled = state.milestones.map((m) {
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
      emit(state.copyWith(milestones: reconciled));
    } else if (result is Err<Milestone>) {
      // Revert if error
      emit(state.copyWith(errorMessage: result.failure.message));
      await load(childId);
    }
  }
}
