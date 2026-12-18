import 'package:equatable/equatable.dart';

import '../../domain/entities/observation.dart';

enum ObservationsStatus { initial, loading, loaded, failure }

class ObservationsState extends Equatable {
  const ObservationsState({
    this.status = ObservationsStatus.initial,
    this.observations = const [],
    this.selectedCategory = 'All',
    this.errorMessage,
  });

  final ObservationsStatus status;
  final List<Observation> observations;
  final String selectedCategory;
  final String? errorMessage;

  List<Observation> get filteredObservations {
    if (selectedCategory == 'All') return observations;
    return observations
        .where((o) => o.category.toLowerCase() == selectedCategory.toLowerCase())
        .toList();
  }

  ObservationsState copyWith({
    ObservationsStatus? status,
    List<Observation>? observations,
    String? selectedCategory,
    String? errorMessage,
  }) =>
      ObservationsState(
        status: status ?? this.status,
        observations: observations ?? this.observations,
        selectedCategory: selectedCategory ?? this.selectedCategory,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, observations, selectedCategory, errorMessage];
}
