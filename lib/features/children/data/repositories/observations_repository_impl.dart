import 'package:uuid/uuid.dart';

import '../../domain/entities/observation.dart';
import '../../domain/repositories/observations_repository.dart';
import '../datasources/observations_remote_data_source.dart';
import '../models/observation_model.dart';

class ObservationsRepositoryImpl implements ObservationsRepository {
  ObservationsRepositoryImpl(this._remote, {this.uuid = const Uuid()});

  final ObservationsRemoteDataSource _remote;
  final Uuid uuid;

  @override
  Future<List<Observation>> getObservationsForChild(String childId) async {
    final models = await _remote.fetchObservations(childId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Observation> addObservation({
    required String childId,
    required String category,
    required String note,
  }) async {
    final model = ObservationModel(
      id: 'obs_${uuid.v4()}',
      childId: childId,
      category: category,
      note: note,
      createdAt: DateTime.now().toUtc(),
    );
    final created = await _remote.createObservation(model);
    return created.toEntity();
  }

  @override
  Future<Observation> updateObservation(Observation observation) async {
    final model = ObservationModel.fromEntity(observation);
    final updated = await _remote.updateObservation(model);
    return updated.toEntity();
  }

  @override
  Future<void> deleteObservation(String observationId) =>
      _remote.deleteObservation(observationId);
}
