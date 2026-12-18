import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import 'package:mommies_groub/core/network/auth_interceptor.dart';
import 'package:mommies_groub/core/network/dio_client.dart';
import 'package:mommies_groub/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mommies_groub/features/treatment_plans/data/datasources/dio_treatment_plans_remote_data_source.dart';
import 'package:mommies_groub/features/treatment_plans/domain/entities/treatment_plan.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

ResponseBody _jsonResponse(Map<String, dynamic> body, int statusCode) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  late MockHttpClientAdapter adapter;
  late MockAuthLocalDataSource local;
  late DioClient client;
  late DioTreatmentPlansRemoteDataSource dataSource;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
  });

  setUp(() {
    adapter = MockHttpClientAdapter();
    local = MockAuthLocalDataSource();
    when(() => local.readToken()).thenAnswer((_) async => 'jwt_mother_1');
    when(() => local.clear()).thenAnswer((_) async {});

    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = adapter;
    client = DioClient(
      authInterceptor: AuthInterceptor(local),
      dio: dio,
    );
    dataSource = DioTreatmentPlansRemoteDataSource(client);
  });

  test('getTreatmentPlans unwraps paginated { items } and maps PENDING_MOTHER_APPROVAL',
      () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': {
          'items': [
            {
              'id': 'plan-3',
              'specialistId': 'spec-1',
              'childId': 'child-1',
              'title': 'Social Communication - Revised',
              'description': 'Upcoming intervention plan',
              'treatmentGoals': 'Improve peer interaction skills.',
              'totalSessions': 2,
              'sessionDurationMinutes': 30,
              'sessionFee': 300,
              'currency': 'EGP',
              'subtotal': 600,
              'discount': 0,
              'totalAmount': 600,
              'status': 'PENDING_MOTHER_APPROVAL',
              'createdAt': '2026-11-21T20:56:33.546Z',
              'specialist': {
                'id': 'spec-1',
                'fullName': 'Dr. Ahmed Fathy',
                'specialty': 'Pediatric Psychology',
              },
              'child': {
                'id': 'child-1',
                'firstName': 'Liam',
                'lastName': 'Bennett',
                'fullName': 'Liam Bennett',
              },
              'sessions': [
                {
                  'id': 'sess-1',
                  'treatmentPlanId': 'plan-3',
                  'sessionNumber': 1,
                  'scheduledAt': '2026-12-28T08:00:00.000Z',
                  'durationMinutes': 30,
                  'sessionFee': 300,
                  'currency': 'EGP',
                  'status': 'SCHEDULED',
                },
                {
                  'id': 'sess-2',
                  'treatmentPlanId': 'plan-3',
                  'sessionNumber': 2,
                  'scheduledAt': '2027-01-04T08:00:00.000Z',
                  'durationMinutes': 30,
                  'sessionFee': 300,
                  'currency': 'EGP',
                  'status': 'SCHEDULED',
                },
              ],
            },
          ],
          'pagination': {'page': 1, 'limit': 20, 'total': 1, 'totalPages': 1},
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final models = await dataSource.getTreatmentPlans(
      childId: 'child-1',
      status: 'PENDING_MOTHER_APPROVAL',
    );

    expect(captured?.path, '/mother/treatment-plans');
    expect(captured?.queryParameters['childId'], 'child-1');
    expect(captured?.queryParameters['status'], 'PENDING_MOTHER_APPROVAL');
    expect(models.length, 1);
    final plan = models.first.toEntity();
    expect(plan.id, 'plan-3');
    expect(plan.status, TreatmentPlanStatus.pendingReview);
    expect(plan.specialistName, 'Dr. Ahmed Fathy');
    expect(plan.childName, 'Liam Bennett');
    expect(plan.sessions.length, 2);
    expect(plan.displayFrequency, 'Weekly');
  });

  test('getTreatmentPlanById handles nullable description/goals, sessions, revisionHistory & progress',
      () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'plan-completed-1',
          'specialistId': 'spec-1',
          'childId': 'child-1',
          'title': 'Behavioral Transition Plan',
          'description': null,
          'treatmentGoals': null,
          'totalSessions': 2,
          'sessionDurationMinutes': 30,
          'sessionFee': 250,
          'currency': 'EGP',
          'subtotal': 500,
          'discount': 0,
          'totalAmount': 500,
          'status': 'COMPLETED',
          'createdAt': '2026-11-21T20:58:59.537Z',
          'specialist': {
            'id': 'spec-1',
            'fullName': 'Dr. Ahmed Fathy',
            'specialty': 'Pediatric Psychology',
          },
          'child': {
            'id': 'child-1',
            'fullName': 'Liam Bennett',
          },
          'sessions': [
            {
              'id': 'sess-1',
              'treatmentPlanId': 'plan-completed-1',
              'sessionNumber': 1,
              'scheduledAt': '2026-12-01T09:00:00.000Z',
              'durationMinutes': 30,
              'sessionFee': 250,
              'currency': 'EGP',
              'status': 'COMPLETED',
              'completionNote': 'Achieved goals',
              'booking': {
                'id': 'bk-1',
                'status': 'COMPLETED',
              },
            },
          ],
          'invoices': [
            {
              'id': 'inv-1',
              'invoiceNumber': 'INV-123',
              'treatmentPlanId': 'plan-completed-1',
              'sessionCount': 2,
              'sessionFee': 250,
              'subtotal': 500,
              'discount': 0,
              'totalAmount': 500,
              'currency': 'EGP',
              'status': 'PAID',
              'paymentStatus': 'PAID',
            },
          ],
          'revisionHistory': [
            {
              'id': 'rev-1',
              'action': 'PLAN_COMPLETED',
              'fromStatus': 'ACTIVE',
              'toStatus': 'COMPLETED',
              'actorRole': 'SPECIALIST',
              'note': 'All planned sessions completed',
              'createdAt': '2026-11-21T21:00:38.732Z',
            },
          ],
          'progress': {
            'totalSessions': 2,
            'completedSessions': 2,
            'upcomingSessions': 0,
            'cancelledSessions': 0,
            'remainingSessions': 0,
            'progressPercentage': 100,
          },
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final plan = (await dataSource.getTreatmentPlanById('plan-completed-1')).toEntity();

    expect(plan.description, isNull);
    expect(plan.treatmentGoals, isNull);
    expect(plan.status, TreatmentPlanStatus.completed);
    expect(plan.invoice?.invoiceNumber, 'INV-123');
    expect(plan.invoice?.isPaid, isTrue);
    expect(plan.sessions.first.bookingId, 'bk-1');
    expect(plan.revisionHistory.first.action, 'PLAN_COMPLETED');
    expect(plan.progress?.progressPercentage, 100);
  });

  test('approvePlan posts to /approve and maps PENDING_PAYMENT with invoice', () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'plan-1',
          'status': 'PENDING_PAYMENT',
          'approvedAt': '2026-11-21T22:00:00.000Z',
          'invoices': [
            {
              'invoiceNumber': 'INV-1763762400000-1234',
              'sessionCount': 4,
              'sessionFee': 250,
              'subtotal': 1000,
              'totalAmount': 1000,
              'currency': 'EGP',
              'status': 'ISSUED',
              'paymentStatus': 'UNPAID',
            },
          ],
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final plan = (await dataSource.approvePlan('plan-1')).toEntity();

    expect(captured?.method, 'POST');
    expect(captured?.path, '/mother/treatment-plans/plan-1/approve');
    expect(plan.status, TreatmentPlanStatus.pendingPayment);
    expect(plan.invoice?.invoiceNumber, 'INV-1763762400000-1234');
    expect(plan.invoice?.totalAmount, 1000);
    expect(plan.invoice?.isPaid, isFalse);
  });

  test('requestModification & declinePlan post bodies and map updated statuses', () async {
    final requests = <RequestOptions>[];
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments[0] as RequestOptions;
      requests.add(req);
      if (req.path.endsWith('/request-modification')) {
        return _jsonResponse({
          'success': true,
          'data': {
            'id': 'plan-1',
            'status': 'MODIFICATION_REQUESTED',
            'motherModificationRequest': 'Prefer afternoon slots',
          },
        }, 200);
      }
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'plan-2',
          'status': 'DECLINED',
          'cancellationReason': 'Family relocating',
        },
      }, 200);
    });

    final modPlan = (await dataSource.requestModification(
      planId: 'plan-1',
      reason: 'School conflict',
      requestedChanges: 'Prefer afternoon slots',
    ))
        .toEntity();
    final decPlan = (await dataSource.declinePlan(
      planId: 'plan-2',
      reason: 'Family relocating',
    ))
        .toEntity();

    expect(requests[0].path, '/mother/treatment-plans/plan-1/request-modification');
    expect(requests[0].data, {
      'reason': 'School conflict',
      'requestedChanges': 'Prefer afternoon slots',
    });
    expect(modPlan.status, TreatmentPlanStatus.modificationRequested);

    expect(requests[1].path, '/mother/treatment-plans/plan-2/decline');
    expect(requests[1].data, {'reason': 'Family relocating'});
    expect(decPlan.status, TreatmentPlanStatus.declined);
  });

  test('getPlanInvoice parses invoice and nested payments', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'inv-9',
          'invoiceNumber': 'INV-9001',
          'treatmentPlanId': 'plan-3',
          'sessionCount': 2,
          'sessionFee': 300,
          'subtotal': 600,
          'discount': 0,
          'totalAmount': 600,
          'currency': 'EGP',
          'status': 'ISSUED',
          'paymentStatus': 'UNPAID',
          'payments': [],
        },
      }, 200);
    });

    final invoice = (await dataSource.getPlanInvoice('plan-3')).toEntity();

    expect(invoice.invoiceNumber, 'INV-9001');
    expect(invoice.totalAmount, 600);
    expect(invoice.isPaid, isFalse);
  });

  test('payPlan unwraps nested { plan, payment } response to ACTIVE with PAID invoice',
      () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': {
          'plan': {
            'id': 'plan-3',
            'status': 'ACTIVE',
            'totalSessions': 2,
            'sessionDurationMinutes': 30,
            'sessionFee': 300,
            'subtotal': 600,
            'discount': 0,
            'totalAmount': 600,
            'currency': 'EGP',
            'invoices': [
              {
                'id': 'inv-9',
                'invoiceNumber': 'INV-9001',
                'treatmentPlanId': 'plan-3',
                'sessionCount': 2,
                'sessionFee': 300,
                'subtotal': 600,
                'discount': 0,
                'totalAmount': 600,
                'currency': 'EGP',
                'status': 'PAID',
                'paymentStatus': 'PAID',
              },
            ],
          },
          'payment': {
            'id': 'pay-1',
            'amount': 600,
            'currency': 'EGP',
            'paymentMethod': 'INSTAPAY',
            'transactionReference': 'TX-MB-101',
            'status': 'PAID',
            'paidAt': '2026-11-22T22:00:00.000Z',
          },
        },
      }, 200);
    });

    final plan = (await dataSource.payPlan(
      planId: 'plan-3',
      paymentMethod: 'INSTAPAY',
      transactionReference: 'TX-MB-101',
    ))
        .toEntity();

    expect(captured?.method, 'POST');
    expect(captured?.path, '/mother/treatment-plans/plan-3/pay');
    expect(captured?.data, {
      'paymentMethod': 'INSTAPAY',
      'transactionReference': 'TX-MB-101',
    });
    expect(plan.status, TreatmentPlanStatus.active);
    expect(plan.invoice?.isPaid, isTrue);
    expect(plan.invoice?.payments.first.transactionReference, 'TX-MB-101');
  });

  test('maps 404 NOT_FOUND and 409 INVALID_PLAN_STATE cleanly', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': false,
        'message': 'Treatment plan not found',
        'error': {'code': 'NOT_FOUND'},
      }, 404);
    });

    await expectLater(
      () => dataSource.getTreatmentPlanById('missing'),
      throwsA(isA<NotFoundException>()),
    );

    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': false,
        'message': 'Plan cannot be approved in its current state',
        'error': {'code': 'INVALID_PLAN_STATE'},
      }, 409);
    });

    await expectLater(
      () => dataSource.approvePlan('plan-draft'),
      throwsA(isA<ValidationException>()),
    );
  });
}
