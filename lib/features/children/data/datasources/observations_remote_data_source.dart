import 'package:uuid/uuid.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/mock/mock_database.dart';
import '../../../../core/mock/mock_latency.dart';
import '../models/observation_model.dart';

abstract interface class ObservationsRemoteDataSource {
  Future<List<ObservationModel>> fetchObservations(String childId);
  Future<ObservationModel> fetchObservationById(String observationId);
  Future<ObservationModel> createObservation(ObservationModel model);
  Future<ObservationModel> updateObservation(ObservationModel model);
  Future<void> deleteObservation(String observationId);
}

class MockObservationsRemoteDataSource implements ObservationsRemoteDataSource {
  MockObservationsRemoteDataSource(this._db, this._latency, {this.uuid = const Uuid()});

  final MockDatabase _db;
  final MockLatency _latency;
  final Uuid uuid;
  static const _table = 'observations';

  @override
  Future<List<ObservationModel>> fetchObservations(String childId) async {
    await _latency();
    final rows = _db.where(_table, (r) => r['childId'] == childId)
      ..sort((a, b) => (b['createdAt'] as String).compareTo(a['createdAt'] as String));
    return rows.map(ObservationModel.fromJson).toList();
  }

  @override
  Future<ObservationModel> fetchObservationById(String observationId) async {
    await _latency();
    final row = _db.findById(_table, observationId);
    if (row == null) throw const NotFoundException('Observation not found');
    return ObservationModel.fromJson(row);
  }

  @override
  Future<ObservationModel> createObservation(ObservationModel model) async {
    await _latency();
    final row = await _db.insert(_table, model.toJson());
    return ObservationModel.fromJson(row);
  }

  @override
  Future<ObservationModel> updateObservation(ObservationModel model) async {
    await _latency();
    final row = await _db.update(_table, model.toJson());
    if (row == null) throw const NotFoundException('Observation not found');
    return ObservationModel.fromJson(row);
  }

  @override
  Future<void> deleteObservation(String observationId) async {
    await _latency();
    final deleted = await _db.delete(_table, observationId);
    if (!deleted) throw const NotFoundException('Observation not found');
  }
}
