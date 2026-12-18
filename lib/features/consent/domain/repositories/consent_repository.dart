import '../../../../core/result/result.dart';
import '../entities/consent_record.dart';

abstract interface class ConsentRepository {
  Future<Result<List<ConsentRecord>>> getConsents({String? childId});

  Future<Result<ConsentRecord>> revokeConsent({
    required String consentId,
    required String reason,
  });

  Future<Result<ConsentRecord>> grantConsent({
    required String consentId,
    List<String>? scope,
  });

  Future<Result<ConsentRecord>> updateConsentScope({
    required String consentId,
    required List<String> scope,
  });
}
