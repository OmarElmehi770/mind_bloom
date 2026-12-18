import '../models/observation_model.dart';

abstract interface class ObservationsRemoteDataSource {
  Future<List<ObservationModel>> fetchObservations(String childId);
  Future<ObservationModel> fetchObservationById(String observationId);
  Future<ObservationModel> createObservation(ObservationModel model);
  Future<ObservationModel> updateObservation(ObservationModel model);
  Future<void> deleteObservation(String observationId);
}
