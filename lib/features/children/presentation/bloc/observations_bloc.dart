import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/repositories/observations_repository.dart';
import 'observations_event.dart';
import 'observations_state.dart';

class ObservationsBloc extends Bloc<ObservationsEvent, ObservationsState> {
  ObservationsBloc(this._repo) : super(const ObservationsState()) {
    on<ObservationsLoadRequested>(_onLoadRequested);
    on<ObservationsCategoryFiltered>(_onCategoryFiltered);
    on<ObservationAdded>(_onAdded);
    on<ObservationUpdated>(_onUpdated);
    on<ObservationDeleted>(_onDeleted);
  }

  final ObservationsRepository _repo;

  Future<void> _onLoadRequested(
    ObservationsLoadRequested event,
    Emitter<ObservationsState> emit,
  ) async {
    emit(state.copyWith(status: ObservationsStatus.loading));
    try {
      final list = await _repo.getObservationsForChild(event.childId);
      emit(ObservationsState(
        status: ObservationsStatus.loaded,
        observations: list,
        selectedCategory: state.selectedCategory,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ObservationsStatus.failure,
        errorMessage: cleanErrorMessage(e),
      ));
    }
  }

  void _onCategoryFiltered(
    ObservationsCategoryFiltered event,
    Emitter<ObservationsState> emit,
  ) {
    emit(state.copyWith(selectedCategory: event.category));
  }

  Future<void> _onAdded(
    ObservationAdded event,
    Emitter<ObservationsState> emit,
  ) async {
    try {
      final created = await _repo.addObservation(
        childId: event.childId,
        category: event.category,
        note: event.note,
      );
      emit(state.copyWith(observations: [created, ...state.observations]));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> _onUpdated(
    ObservationUpdated event,
    Emitter<ObservationsState> emit,
  ) async {
    try {
      final updated = await _repo.updateObservation(event.observation);
      final updatedList = state.observations
          .map((o) => o.id == event.observation.id ? updated : o)
          .toList();
      emit(state.copyWith(observations: updatedList));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> _onDeleted(
    ObservationDeleted event,
    Emitter<ObservationsState> emit,
  ) async {
    try {
      await _repo.deleteObservation(event.observationId);
      final updatedList =
          state.observations.where((o) => o.id != event.observationId).toList();
      emit(state.copyWith(observations: updatedList));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
    }
  }
}
