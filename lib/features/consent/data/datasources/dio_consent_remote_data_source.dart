import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_exception_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../../../children/data/datasources/children_remote_data_source.dart';
import '../models/consent_model.dart';
import 'consent_remote_data_source.dart';

/// Real REST implementation of [ConsentRemoteDataSource] backed by [DioClient].
///
/// Consents on the backend are scoped per child (`/mother/children/:childId/consents`)
/// and are binary (`isActive`, `revokedAt`). This data source aggregates consents across
/// the mother's children for the Consent Manager dashboard and synthesizes clean UI
/// audit/scope metadata in Hybrid Mode.
class DioConsentRemoteDataSource implements ConsentRemoteDataSource {
  DioConsentRemoteDataSource(this._client, this._childrenDataSource);

  final DioClient _client;
  final ChildrenRemoteDataSource _childrenDataSource;

  final Map<String, ConsentModel> _consentCache = {};
  final Map<String, List<String>> _localScopeOverrides = {};
  final Map<String, List<ConsentAuditEntryModel>> _localAuditExtras = {};

  @override
  Future<List<ConsentModel>> getConsents({String? childId}) async {
    try {
      final children = await _childrenDataSource.fetchChildren('');
      final childNameById = <String, String>{
        for (final c in children) c.id: c.name,
      };

      final targetChildIds = (childId != null && childId.isNotEmpty)
          ? <String>[childId]
          : children.map((c) => c.id).toList();

      if (targetChildIds.isEmpty) return const [];

      final responses = await Future.wait(
        targetChildIds.map(
          (cid) => _client.dio.get<dynamic>('/mother/children/$cid/consents'),
        ),
      );

      final aggregated = <ConsentModel>[];
      for (var i = 0; i < targetChildIds.length; i++) {
        final cid = targetChildIds[i];
        final data = ApiExceptionMapper.unwrapEnvelope(responses[i].data);
        if (data is! List<dynamic>) {
          throw const ServerException('Unexpected response format from server.');
        }

        for (final item in data) {
          final json = item as Map<String, dynamic>;
          final id = json['id'] as String;
          final baseModel = ConsentModel.fromJson(
            json,
            childNameOverride: childNameById[cid],
            scopeOverride: _localScopeOverrides[id],
          );
          final extras = _localAuditExtras[id];
          final merged = extras == null || extras.isEmpty
              ? baseModel
              : baseModel.copyWith(
                  auditLog: [...baseModel.auditLog, ...extras],
                );
          _consentCache[merged.id] = merged;
          aggregated.add(merged);
        }
      }

      aggregated.sort((a, b) => b.grantedAt.compareTo(a.grantedAt));
      return aggregated;
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  /// Grants or reactivates consent directly for a child + specialist pair.
  Future<ConsentModel> grantConsentForChild({
    required String childId,
    required String specialistId,
    String? childName,
    List<String>? scope,
  }) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/mother/children/$childId/consents',
        data: {'specialistId': specialistId},
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }

      final id = data['id'] as String;
      if (scope != null) {
        _localScopeOverrides[id] = List<String>.from(scope);
      }

      final cached = _consentCache[id];
      final model = ConsentModel.fromJson(
        data,
        childNameOverride: childName ?? cached?.childName,
        scopeOverride: _localScopeOverrides[id] ?? cached?.scope,
      );
      final extras = _localAuditExtras[id] ?? const <ConsentAuditEntryModel>[];
      final merged = extras.isEmpty
          ? model
          : model.copyWith(auditLog: [...model.auditLog, ...extras]);
      _consentCache[merged.id] = merged;
      return merged;
    } on DioException catch (e) {
      final body = e.response?.data;
      final errorCode = (body is Map && body['error'] is Map)
          ? body['error']['code'] as String?
          : null;
      if (errorCode == 'CONSENT_ALREADY_ACTIVE') {
        final existing = await getConsents(childId: childId);
        for (final c in existing) {
          if (c.specialistId == specialistId && c.isGranted) {
            return c;
          }
        }
      }
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  Future<ConsentModel> _resolveCachedConsent(String consentId) async {
    var cached = _consentCache[consentId];
    if (cached == null) {
      await getConsents();
      cached = _consentCache[consentId];
    }
    if (cached == null) {
      throw NotFoundException('Consent record not found: $consentId');
    }
    return cached;
  }

  @override
  Future<ConsentModel> grantConsent({
    required String consentId,
    List<String>? scope,
  }) async {
    final cached = await _resolveCachedConsent(consentId);
    final resolvedScope = scope ?? _localScopeOverrides[consentId] ?? cached.scope;
    return grantConsentForChild(
      childId: cached.childId,
      specialistId: cached.specialistId,
      childName: cached.childName,
      scope: resolvedScope,
    );
  }

  @override
  Future<ConsentModel> revokeConsent({
    required String consentId,
    required String reason,
  }) async {
    try {
      final cached = await _resolveCachedConsent(consentId);
      final response = await _client.dio.delete<dynamic>(
        '/mother/children/${cached.childId}/consents/$consentId',
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }

      final now = DateTime.now().toUtc();
      final detail = reason.trim().isNotEmpty
          ? reason.trim()
          : 'Mother revoked clinical record access.';
      final extras = List<ConsentAuditEntryModel>.from(
        _localAuditExtras[consentId] ?? const <ConsentAuditEntryModel>[],
      )..add(ConsentAuditEntryModel(
          id: 'aud_${now.millisecondsSinceEpoch}',
          action: 'REVOKED',
          timestamp: now,
          details: detail,
        ));
      _localAuditExtras[consentId] = extras;

      final base = ConsentModel.fromJson(
        data,
        childNameOverride: cached.childName,
        scopeOverride: _localScopeOverrides[consentId] ?? cached.scope,
      );
      final merged = base.copyWith(
        isGranted: false,
        revokedAt: base.revokedAt ?? now,
        auditLog: [
          if (base.auditLog.isNotEmpty) base.auditLog.first,
          ...extras,
        ],
      );
      _consentCache[merged.id] = merged;
      return merged;
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<ConsentModel> updateConsentScope({
    required String consentId,
    required List<String> scope,
  }) async {
    // Hybrid Mode: backend consent does not yet persist per-category scope arrays.
    final cached = await _resolveCachedConsent(consentId);
    final updatedScope = List<String>.from(scope);
    _localScopeOverrides[consentId] = updatedScope;

    final now = DateTime.now().toUtc();
    final entry = ConsentAuditEntryModel(
      id: 'aud_${now.millisecondsSinceEpoch}',
      action: 'SCOPE_UPDATED',
      timestamp: now,
      details: 'Record access scope modified locally to: ${updatedScope.join(', ')}.',
    );
    final extras = List<ConsentAuditEntryModel>.from(
      _localAuditExtras[consentId] ?? const <ConsentAuditEntryModel>[],
    )..add(entry);
    _localAuditExtras[consentId] = extras;

    final updated = cached.copyWith(
      scope: updatedScope,
      auditLog: [...cached.auditLog, entry],
    );
    _consentCache[consentId] = updated;
    return updated;
  }
}
