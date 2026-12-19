import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/entities/observation.dart';
import '../../domain/repositories/observations_repository.dart';
import 'observations_state.dart';

class ObservationsCubit extends Cubit<ObservationsState> {
  ObservationsCubit(this._repo) : super(ObservationsInitial());

  final ObservationsRepository _repo;

  Future<void> loadObservations(String childId) async {
    if (state is ObservationsLoading) return;
    final category = state is ObservationsSuccess
        ? (state as ObservationsSuccess).selectedCategory
        : 'All';
    emit(ObservationsLoading());
    try {
      final list = await _repo.getObservationsForChild(childId);
      emit(ObservationsSuccess(observations: list, selectedCategory: category));
    } catch (e) {
      emit(ObservationsError(message: cleanErrorMessage(e)));
    }
  }

  void filterByCategory(String category) {
    if (state is! ObservationsSuccess) return;
    final current = state as ObservationsSuccess;
    emit(
      ObservationsSuccess(
        observations: current.observations,
        selectedCategory: category,
      ),
    );
  }

  Future<void> addObservation({
    required String childId,
    required String category,
    required String note,
  }) async {
    if (state is ObservationsLoading ||
        (state is ObservationsSuccess &&
            (state as ObservationsSuccess).isSubmitting)) {
      return;
    }

    final current = state is ObservationsSuccess
        ? state as ObservationsSuccess
        : null;
    final currentList = current?.observations ?? <Observation>[];
    final currentCategory = current?.selectedCategory ?? 'All';

    if (current != null) {
      emit(
        ObservationsSuccess(
          observations: currentList,
          selectedCategory: currentCategory,
          isSubmitting: true,
        ),
      );
    }

    try {
      final created = await _repo.addObservation(
        childId: childId,
        category: category,
        note: note,
      );
      emit(
        ObservationsSuccess(
          observations: [created, ...currentList],
          selectedCategory: currentCategory,
        ),
      );
    } catch (e) {
      emit(
        ObservationsSuccess(
          observations: currentList,
          selectedCategory: currentCategory,
          errorMessage: cleanErrorMessage(e),
        ),
      );
    }
  }

  Future<void> updateObservation(Observation observation) async {
    if (state is! ObservationsSuccess) return;
    final current = state as ObservationsSuccess;
    if (current.isSubmitting) return;

    emit(
      ObservationsSuccess(
        observations: current.observations,
        selectedCategory: current.selectedCategory,
        isSubmitting: true,
      ),
    );

    try {
      final updated = await _repo.updateObservation(observation);
      final updatedList = current.observations
          .map((o) => o.id == observation.id ? updated : o)
          .toList();
      emit(
        ObservationsSuccess(
          observations: updatedList,
          selectedCategory: current.selectedCategory,
        ),
      );
    } catch (e) {
      emit(
        ObservationsSuccess(
          observations: current.observations,
          selectedCategory: current.selectedCategory,
          errorMessage: cleanErrorMessage(e),
        ),
      );
    }
  }

  Future<void> deleteObservation(String observationId) async {
    if (state is! ObservationsSuccess) return;
    final current = state as ObservationsSuccess;
    if (current.isSubmitting) return;

    emit(
      ObservationsSuccess(
        observations: current.observations,
        selectedCategory: current.selectedCategory,
        isSubmitting: true,
      ),
    );

    try {
      await _repo.deleteObservation(observationId);
      final updatedList = current.observations
          .where((o) => o.id != observationId)
          .toList();
      emit(
        ObservationsSuccess(
          observations: updatedList,
          selectedCategory: current.selectedCategory,
        ),
      );
    } catch (e) {
      emit(
        ObservationsSuccess(
          observations: current.observations,
          selectedCategory: current.selectedCategory,
          errorMessage: cleanErrorMessage(e),
        ),
      );
    }
  }
}
