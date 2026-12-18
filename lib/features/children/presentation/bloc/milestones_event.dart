import 'package:equatable/equatable.dart';

sealed class MilestonesEvent extends Equatable {
  const MilestonesEvent();

  @override
  List<Object?> get props => [];
}

final class MilestonesLoadRequested extends MilestonesEvent {
  const MilestonesLoadRequested(this.childId);

  final String childId;

  @override
  List<Object?> get props => [childId];
}

final class MilestoneToggled extends MilestonesEvent {
  const MilestoneToggled({
    required this.milestoneId,
    required this.childId,
    required this.completed,
  });

  final String milestoneId;
  final String childId;
  final bool completed;

  @override
  List<Object?> get props => [milestoneId, childId, completed];
}
