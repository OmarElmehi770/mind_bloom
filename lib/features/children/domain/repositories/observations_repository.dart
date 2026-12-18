import '../entities/observation.dart';

abstract interface class ObservationsRepository {
  Future<List<Observation>> getObservationsForChild(String childId);
  Future<Observation> addObservation({
    required String childId,
    required String category,
    required String note,
  });
  Future<Observation> updateObservation(Observation observation);
  Future<void> deleteObservation(String observationId);
}
