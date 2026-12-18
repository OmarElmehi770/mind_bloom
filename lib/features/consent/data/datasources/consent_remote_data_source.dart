import '../../../../core/error/exceptions.dart';
import '../../../../core/mock/mock_database.dart';
import '../models/consent_model.dart';

abstract interface class ConsentRemoteDataSource {
  Future<List<ConsentModel>> getConsents({String? childId});

  Future<ConsentModel> revokeConsent({
    required String consentId,
    required String reason,
  });

  Future<ConsentModel> grantConsent({
    required String consentId,
    List<String>? scope,
  });

  Future<ConsentModel> updateConsentScope({
    required String consentId,
    required List<String> scope,
  });
}

class ConsentRemoteDataSourceImpl implements ConsentRemoteDataSource {
  const ConsentRemoteDataSourceImpl(this._db);

  final MockDatabase _db;

  @override
  Future<List<ConsentModel>> getConsents({String? childId}) async {
    var list = _db.all('consents');
    if (childId != null && childId.isNotEmpty) {
      list = list.where((item) => item['childId'] == childId).toList();
    }
    return list.map((json) => ConsentModel.fromJson(json)).toList();
  }

  @override
  Future<ConsentModel> revokeConsent({
    required String consentId,
    required String reason,
  }) async {
    final record = _db.findById('consents', consentId);
    if (record == null) {
      throw NotFoundException('Consent not found: $consentId');
    }

    final nowIso = DateTime.now().toIso8601String();
    final auditLog = List<Map<String, dynamic>>.from(
        (record['auditLog'] as List<dynamic>?) ?? []);
    auditLog.add({
      'id': 'aud_${DateTime.now().millisecondsSinceEpoch}',
      'action': 'REVOKED',
      'timestamp': nowIso,
      'details': reason.isNotEmpty ? reason : 'Consent revoked by mother.',
    });

    final updated = await _db.update('consents', {
      ...record,
      'id': consentId,
      'isGranted': false,
      'revokedAt': nowIso,
      'auditLog': auditLog,
    });

    if (updated == null) {
      throw Exception('Failed to update consent: $consentId');
    }

    return ConsentModel.fromJson(updated);
  }

  @override
  Future<ConsentModel> grantConsent({
    required String consentId,
    List<String>? scope,
  }) async {
    final record = _db.findById('consents', consentId);
    if (record == null) {
      throw NotFoundException('Consent not found: $consentId');
    }

    final nowIso = DateTime.now().toIso8601String();
    final auditLog = List<Map<String, dynamic>>.from(
        (record['auditLog'] as List<dynamic>?) ?? []);
    auditLog.add({
      'id': 'aud_${DateTime.now().millisecondsSinceEpoch}',
      'action': 'GRANTED',
      'timestamp': nowIso,
      'details': 'Clinical record access granted by mother.',
    });

    final updated = await _db.update('consents', {
      ...record,
      'id': consentId,
      'isGranted': true,
      'scope': ?scope,
      'grantedAt': nowIso,
      'revokedAt': null,
      'auditLog': auditLog,
    });

    if (updated == null) {
      throw Exception('Failed to update consent: $consentId');
    }

    return ConsentModel.fromJson(updated);
  }

  @override
  Future<ConsentModel> updateConsentScope({
    required String consentId,
    required List<String> scope,
  }) async {
    final record = _db.findById('consents', consentId);
    if (record == null) {
      throw NotFoundException('Consent not found: $consentId');
    }

    final nowIso = DateTime.now().toIso8601String();
    final auditLog = List<Map<String, dynamic>>.from(
        (record['auditLog'] as List<dynamic>?) ?? []);
    auditLog.add({
      'id': 'aud_${DateTime.now().millisecondsSinceEpoch}',
      'action': 'SCOPE_UPDATED',
      'timestamp': nowIso,
      'details': 'Record access scope modified to: ${scope.join(', ')}.',
    });

    final updated = await _db.update('consents', {
      ...record,
      'id': consentId,
      'scope': scope,
      'auditLog': auditLog,
    });

    if (updated == null) {
      throw Exception('Failed to update consent: $consentId');
    }

    return ConsentModel.fromJson(updated);
  }
}
