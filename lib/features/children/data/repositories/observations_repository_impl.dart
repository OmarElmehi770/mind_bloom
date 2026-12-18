import 'package:uuid/uuid.dart';

import '../../../../core/result/result.dart';
import '../../domain/entities/observation.dart';
import '../../domain/repositories/observations_repository.dart';
import '../datasources/observations_remote_data_source.dart';
import '../models/observation_model.dart';

class ObservationsRepositoryImpl implements ObservationsRepository {
  ObservationsRepositoryImpl(this._remote, {this.uuid = const Uuid()});

  final ObservationsRemoteDataSource _remote;
  final Uuid uuid;

  @override
  Future<Result<List<Observation>>> getObservationsForChild(String childId) => guard(() async {
        final models = await _remote.fetchObservations(childId);
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<Result<Observation>> addObservation({
    required String childId,
    required String category,
    required String note,
  }) =>
      guard(() async {
        final model = ObservationModel(
          id: 'obs_${uuid.v4()}',
          childId: childId,
          category: category,
          note: note,
          createdAt: DateTime.now().toUtc(),
        );
        final created = await _remote.createObservation(model);
        return created.toEntity();
      });

  @override
  Future<Result<Observation>> updateObservation(Observation observation) => guard(() async {
        final model = ObservationModel.fromEntity(observation);
        final updated = await _remote.updateObservation(model);
        return updated.toEntity();
      });

  @override
  Future<Result<void>> deleteObservation(String observationId) =>
      guard(() => _remote.deleteObservation(observationId));
}
