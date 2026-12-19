import '../../../../core/utils/age_calculator.dart';
import '../../domain/entities/milestone.dart';

abstract class MilestonesState {}

class MilestonesInitial extends MilestonesState {}

class MilestonesLoading extends MilestonesState {}

class MilestonesSuccess extends MilestonesState {
  final List<Milestone> milestones;
  final String? errorMessage;

  MilestonesSuccess({required this.milestones, this.errorMessage});

  List<Milestone> forAgeBand(AgeBand band) =>
      milestones.where((m) => m.ageBand == band).toList();

  int totalForAgeBand(AgeBand band) => forAgeBand(band).length;

  int completedForAgeBand(AgeBand band) =>
      forAgeBand(band).where((m) => m.isCompleted).length;

  double progressForAgeBand(AgeBand band) {
    final total = totalForAgeBand(band);
    if (total == 0) return 0.0;
    return completedForAgeBand(band) / total;
  }
}

class MilestonesError extends MilestonesState {
  final String message;
  MilestonesError({required this.message});
}
