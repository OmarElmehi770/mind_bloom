import 'package:equatable/equatable.dart';

import '../../domain/entities/observation.dart';

sealed class ObservationsEvent extends Equatable {
  const ObservationsEvent();

  @override
  List<Object?> get props => [];
}

final class ObservationsLoadRequested extends ObservationsEvent {
  const ObservationsLoadRequested(this.childId);

  final String childId;

  @override
  List<Object?> get props => [childId];
}

final class ObservationsCategoryFiltered extends ObservationsEvent {
  const ObservationsCategoryFiltered(this.category);

  final String category;

  @override
  List<Object?> get props => [category];
}

final class ObservationAdded extends ObservationsEvent {
  const ObservationAdded({
    required this.childId,
    required this.category,
    required this.note,
  });

  final String childId;
  final String category;
  final String note;

  @override
  List<Object?> get props => [childId, category, note];
}

final class ObservationUpdated extends ObservationsEvent {
  const ObservationUpdated(this.observation);

  final Observation observation;

  @override
  List<Object?> get props => [observation];
}

final class ObservationDeleted extends ObservationsEvent {
  const ObservationDeleted(this.observationId);

  final String observationId;

  @override
  List<Object?> get props => [observationId];
}
