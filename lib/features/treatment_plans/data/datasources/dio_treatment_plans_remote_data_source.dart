import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_exception_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../models/treatment_plan_model.dart';
import 'treatment_plans_remote_data_source.dart';

/// Real REST implementation of [TreatmentPlansRemoteDataSource] backed by [DioClient].
class DioTreatmentPlansRemoteDataSource
    implements TreatmentPlansRemoteDataSource {
  const DioTreatmentPlansRemoteDataSource(this._client);

  final DioClient _client;

  @override
  Future<List<TreatmentPlanModel>> getTreatmentPlans({
    String? childId,
    String? status,
  }) async {
    try {
      final response = await _client.dio.get<dynamic>(
        '/mother/treatment-plans',
        queryParameters: {
          'page': 1,
          'limit': 50,
          if (childId != null && childId.isNotEmpty) 'childId': childId,
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      final List<dynamic> items;
      if (data is Map<String, dynamic> && data['items'] is List<dynamic>) {
        items = data['items'] as List<dynamic>;
      } else if (data is List<dynamic>) {
        items = data;
      } else {
        throw const ServerException('Unexpected response format from server.');
      }
      return items
          .map((e) => TreatmentPlanModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<TreatmentPlanModel> getTreatmentPlanById(String planId) async {
    try {
      final response =
          await _client.dio.get<dynamic>('/mother/treatment-plans/$planId');
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return TreatmentPlanModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<TreatmentPlanModel> approvePlan(String planId) async {
    try {
      final response = await _client.dio
          .post<dynamic>('/mother/treatment-plans/$planId/approve');
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return TreatmentPlanModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<TreatmentPlanModel> requestModification({
    required String planId,
    required String reason,
    required String requestedChanges,
  }) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/mother/treatment-plans/$planId/request-modification',
        data: {
          'reason': reason,
          'requestedChanges': requestedChanges,
        },
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return TreatmentPlanModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<TreatmentPlanModel> declinePlan({
    required String planId,
    required String reason,
  }) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/mother/treatment-plans/$planId/decline',
        data: {'reason': reason},
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return TreatmentPlanModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<TreatmentInvoiceModel> getPlanInvoice(String planId) async {
    try {
      final response = await _client.dio
          .get<dynamic>('/mother/treatment-plans/$planId/invoice');
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return TreatmentInvoiceModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<TreatmentPlanModel> payPlan({
    required String planId,
    required String paymentMethod,
    required String transactionReference,
  }) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/mother/treatment-plans/$planId/pay',
        data: {
          'paymentMethod': paymentMethod,
          'transactionReference': transactionReference,
        },
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return TreatmentPlanModel.fromPayResponse(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }
}
