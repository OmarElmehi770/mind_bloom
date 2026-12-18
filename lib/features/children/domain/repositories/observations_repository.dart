import '../../../../core/result/result.dart';
import '../entities/observation.dart';

abstract interface class ObservationsRepository {
  Future<Result<List<Observation>>> getObservationsForChild(String childId);
  Future<Result<Observation>> addObservation({
    required String childId,
    required String category,
    required String note,
  });
  Future<Result<Observation>> updateObservation(Observation observation);
  Future<Result<void>> deleteObservation(String observationId);
}
