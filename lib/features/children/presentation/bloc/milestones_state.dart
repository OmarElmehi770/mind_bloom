import 'package:equatable/equatable.dart';

import '../../../../core/utils/age_calculator.dart';
import '../../domain/entities/milestone.dart';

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

  /// Milestones filtered to a specific age band.
  List<Milestone> forAgeBand(AgeBand band) =>
      milestones.where((m) => m.ageBand == band).toList();

  /// Total count for this age band.
  int totalForAgeBand(AgeBand band) => forAgeBand(band).length;

  /// Completed count for this age band.
  int completedForAgeBand(AgeBand band) =>
      forAgeBand(band).where((m) => m.isCompleted).length;

  /// Completion percentage in [0, 1].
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
