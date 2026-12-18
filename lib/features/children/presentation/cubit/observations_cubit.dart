import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../domain/entities/observation.dart';
import '../../domain/repositories/observations_repository.dart';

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

class ObservationsCubit extends Cubit<ObservationsState> {
  ObservationsCubit(this._repo) : super(const ObservationsState());

  final ObservationsRepository _repo;

  Future<void> load(String childId) async {
    emit(state.copyWith(status: ObservationsStatus.loading));
    final result = await _repo.getObservationsForChild(childId);
    emit(switch (result) {
      Ok(data: final list) => ObservationsState(
          status: ObservationsStatus.loaded,
          observations: list,
          selectedCategory: state.selectedCategory,
        ),
      Err(:final failure) => state.copyWith(
          status: ObservationsStatus.failure,
          errorMessage: failure.message,
        ),
    });
  }

  void filterCategory(String category) {
    emit(state.copyWith(selectedCategory: category));
  }

  Future<void> addObservation({
    required String childId,
    required String category,
    required String note,
  }) async {
    final result = await _repo.addObservation(
      childId: childId,
      category: category,
      note: note,
    );
    if (result is Ok<Observation>) {
      emit(state.copyWith(
        observations: [result.data, ...state.observations],
      ));
    } else if (result is Err<Observation>) {
      emit(state.copyWith(errorMessage: result.failure.message));
    }
  }

  Future<void> updateObservation(Observation observation) async {
    final result = await _repo.updateObservation(observation);
    if (result is Ok<Observation>) {
      final updatedList = state.observations.map((o) {
        return o.id == observation.id ? result.data : o;
      }).toList();
      emit(state.copyWith(observations: updatedList));
    } else if (result is Err<Observation>) {
      emit(state.copyWith(errorMessage: result.failure.message));
    }
  }

  Future<void> deleteObservation(String observationId) async {
    final result = await _repo.deleteObservation(observationId);
    if (result is Ok) {
      final updatedList = state.observations.where((o) => o.id != observationId).toList();
      emit(state.copyWith(observations: updatedList));
    } else if (result is Err) {
      emit(state.copyWith(errorMessage: result.failure.message));
    }
  }
}
