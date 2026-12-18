import '../../../../core/result/result.dart';
import '../../domain/entities/consent_record.dart';
import '../../domain/repositories/consent_repository.dart';
import '../datasources/consent_remote_data_source.dart';

class ConsentRepositoryImpl implements ConsentRepository {
  const ConsentRepositoryImpl(this._remoteDataSource);

  final ConsentRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<ConsentRecord>>> getConsents({String? childId}) =>
      guard(() async {
        final models = await _remoteDataSource.getConsents(childId: childId);
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<Result<ConsentRecord>> revokeConsent({
    required String consentId,
    required String reason,
  }) =>
      guard(() async {
        final model = await _remoteDataSource.revokeConsent(
          consentId: consentId,
          reason: reason,
        );
        return model.toEntity();
      });

  @override
  Future<Result<ConsentRecord>> grantConsent({
    required String consentId,
    List<String>? scope,
  }) =>
      guard(() async {
        final model = await _remoteDataSource.grantConsent(
          consentId: consentId,
          scope: scope,
        );
        return model.toEntity();
      });

  @override
  Future<Result<ConsentRecord>> updateConsentScope({
    required String consentId,
    required List<String> scope,
  }) =>
      guard(() async {
        final model = await _remoteDataSource.updateConsentScope(
          consentId: consentId,
          scope: scope,
        );
        return model.toEntity();
      });
}
