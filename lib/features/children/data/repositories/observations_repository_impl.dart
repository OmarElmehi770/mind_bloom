import 'package:uuid/uuid.dart';

import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/utils/app_types.dart';
import '../../domain/entities/observation.dart';
import '../../domain/repositories/observations_repository.dart';
import '../datasources/observations_remote_data_source.dart';
import '../models/observation_model.dart';

class ObservationsRepositoryImpl implements ObservationsRepository {
  ObservationsRepositoryImpl(
    this._remote,
    this._storage, {
    this.uuid = const Uuid(),
  });

  final ObservationsRemoteDataSource _remote;
  final LocalStorageService _storage;
  final Uuid uuid;

  @override
  Future<List<Observation>> getObservationsForChild(String childId) async {
    try {
      final models = await _remote.fetchObservations(childId);
      await _storage.saveObservations(
        childId,
        models.map((m) => m.toJson()).toList(),
      );
      return models.map((m) => m.toEntity()).toList();
    } catch (_) {
      final cached = _storage.getObservations(childId);
      if (cached != null) {
        return cached
            .map(ObservationModel.fromJson)
            .map((m) => m.toEntity())
            .toList();
      }
      rethrow;
    }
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

    late ObservationModel saved;
    try {
      saved = await _remote.createObservation(model);
    } catch (e) {
      if (!isNetworkError(e)) rethrow;
      saved = model;
    }

    final existing =
        _storage.getObservations(childId) ?? <Map<String, dynamic>>[];
    existing.insert(0, saved.toJson());
    await _storage.saveObservations(childId, existing);

    return saved.toEntity();
  }

  @override
  Future<Observation> updateObservation(Observation observation) async {
    final model = ObservationModel.fromEntity(observation);
    ObservationModel saved = model;
    try {
      saved = await _remote.updateObservation(model);
    } catch (e) {
      final isUnsupported = e.toString().toLowerCase().contains(
        'not supported',
      );
      if (!isNetworkError(e) && !isUnsupported) rethrow;
    }

    final existing =
        _storage.getObservations(observation.childId) ??
        <Map<String, dynamic>>[];
    final index = existing.indexWhere((o) => o['id'] == observation.id);
    if (index >= 0) {
      existing[index] = saved.toJson();
      await _storage.saveObservations(observation.childId, existing);
    }
    return saved.toEntity();
  }

  @override
  Future<void> deleteObservation(String observationId) async {
    try {
      await _remote.deleteObservation(observationId);
    } catch (e) {
      final isUnsupported = e.toString().toLowerCase().contains(
        'not supported',
      );
      if (!isNetworkError(e) && !isUnsupported) rethrow;
    }
    await _storage.removeObservationFromAllCaches(observationId);
  }
}
