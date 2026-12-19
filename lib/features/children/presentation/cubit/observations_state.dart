import '../../domain/entities/observation.dart';

abstract class ObservationsState {}

class ObservationsInitial extends ObservationsState {}

class ObservationsLoading extends ObservationsState {}

class ObservationsSuccess extends ObservationsState {
  final List<Observation> observations;
  final String selectedCategory;
  final bool isSubmitting;
  final String? errorMessage;

  ObservationsSuccess({
    required this.observations,
    this.selectedCategory = 'All',
    this.isSubmitting = false,
    this.errorMessage,
  });

  List<Observation> get filteredObservations {
    if (selectedCategory == 'All') return observations;
    return observations
        .where(
          (o) => o.category.toLowerCase() == selectedCategory.toLowerCase(),
        )
        .toList();
  }
}

class ObservationsError extends ObservationsState {
  final String message;
  ObservationsError({required this.message});
}
