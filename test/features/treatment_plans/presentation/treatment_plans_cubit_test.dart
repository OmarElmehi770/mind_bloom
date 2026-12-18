import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/error/failures.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/treatment_plans/domain/entities/treatment_plan.dart';
import 'package:mommies_groub/features/treatment_plans/domain/repositories/treatment_plans_repository.dart';
import 'package:mommies_groub/features/treatment_plans/presentation/cubit/treatment_plans_cubit.dart';
import 'package:mommies_groub/features/treatment_plans/presentation/cubit/treatment_plans_state.dart';

class MockTreatmentPlansRepository extends Mock
    implements TreatmentPlansRepository {}

TreatmentPlan _makePlan(
  String id,
  TreatmentPlanStatus status, {
  TreatmentInvoice? invoice,
}) {
  return TreatmentPlan(
    id: id,
    specialistId: 'spec-1',
    specialistName: 'Dr. Ahmed Fathy',
    specialistSpecialty: 'Pediatric Psychology',
    specialistAvatarInitials: 'AF',
    childId: 'child-1',
    childName: 'Liam Bennett',
    title: 'Plan $id',
    description: 'Description',
    treatmentGoals: 'Goals',
    totalSessions: 2,
    sessionDurationMinutes: 30,
    sessionFee: 300,
    currency: 'EGP',
    subtotal: 600,
    discount: 0,
    totalAmount: 600,
    status: status,
    createdAt: DateTime.utc(2026, 11, 21),
    invoice: invoice,
  );
}

void main() {
  late MockTreatmentPlansRepository repo;
  late TreatmentPlansCubit cubit;

  const sampleUnpaidInvoice = TreatmentInvoice(
    id: 'inv-1',
    invoiceNumber: 'INV-100',
    treatmentPlanId: 'p_pending',
    sessionCount: 2,
    sessionFee: 300,
    subtotal: 600,
    discount: 0,
    totalAmount: 600,
    currency: 'EGP',
    status: 'ISSUED',
    paymentStatus: 'UNPAID',
  );

  final samplePlans = [
    _makePlan('p_review', TreatmentPlanStatus.pendingReview),
    _makePlan('p_payment', TreatmentPlanStatus.pendingPayment),
    _makePlan('p_active', TreatmentPlanStatus.active),
    _makePlan('p_mod', TreatmentPlanStatus.modificationRequested),
    _makePlan('p_declined', TreatmentPlanStatus.declined),
    _makePlan('p_completed', TreatmentPlanStatus.completed),
  ];

  setUp(() {
    repo = MockTreatmentPlansRepository();
    cubit = TreatmentPlansCubit(repo);
  });

  tearDown(() => cubit.close());

  test('loadPlans & setFilter filter across all 7 status categories accurately',
      () async {
    when(() => repo.getTreatmentPlans(
          childId: any(named: 'childId'),
          status: any(named: 'status'),
        )).thenAnswer((_) async => Ok(samplePlans));

    await cubit.loadPlans();

    expect(cubit.state.status, TreatmentPlansStatus.success);
    expect(cubit.state.filteredPlans.length, 6);

    cubit.setFilter(TreatmentPlanFilter.pendingReview);
    expect(cubit.state.filteredPlans.map((p) => p.id), ['p_review']);

    cubit.setFilter(TreatmentPlanFilter.pendingPayment);
    expect(cubit.state.filteredPlans.map((p) => p.id), ['p_payment']);

    cubit.setFilter(TreatmentPlanFilter.active);
    expect(cubit.state.filteredPlans.map((p) => p.id), ['p_active']);

    cubit.setFilter(TreatmentPlanFilter.modificationRequested);
    expect(cubit.state.filteredPlans.map((p) => p.id), ['p_mod']);

    cubit.setFilter(TreatmentPlanFilter.declined);
    expect(cubit.state.filteredPlans.map((p) => p.id), ['p_declined']);

    cubit.setFilter(TreatmentPlanFilter.completed);
    expect(cubit.state.filteredPlans.map((p) => p.id), ['p_completed']);

    cubit.setFilter(TreatmentPlanFilter.all);
    expect(cubit.state.filteredPlans.length, 6);
  });

  test('approvePlan transitions to pendingPayment, preserves rich metadata, and sets invoice',
      () async {
    final fullReview = _makePlan('p_pending', TreatmentPlanStatus.pendingReview);
    when(() => repo.getTreatmentPlanById('p_pending'))
        .thenAnswer((_) async => Ok(fullReview));
    await cubit.loadPlanDetail('p_pending');

    final sparseApproved = TreatmentPlan(
      id: 'p_pending',
      specialistId: 'spec-1',
      specialistName: 'Specialist',
      specialistSpecialty: 'Pediatric Specialist',
      specialistAvatarInitials: 'SP',
      childId: 'child-1',
      childName: 'Child',
      title: 'Treatment Plan',
      totalSessions: 0,
      sessionDurationMinutes: 30,
      sessionFee: 0,
      currency: 'EGP',
      subtotal: 0,
      discount: 0,
      totalAmount: 0,
      status: TreatmentPlanStatus.pendingPayment,
      createdAt: DateTime.utc(2026, 11, 21),
      invoice: sampleUnpaidInvoice,
    );
    when(() => repo.approvePlan('p_pending'))
        .thenAnswer((_) async => Ok(sparseApproved));
    // Subsequent detail refresh also fails or is unstubbed -> keeps merged data safely.
    when(() => repo.getTreatmentPlanById('p_pending'))
        .thenAnswer((_) async => const Err(ServerFailure('skip')));

    final ok = await cubit.approvePlan('p_pending');

    expect(ok, isTrue);
    expect(cubit.state.selectedPlan?.status, TreatmentPlanStatus.pendingPayment);
    expect(cubit.state.selectedPlan?.specialistName, 'Dr. Ahmed Fathy');
    expect(cubit.state.selectedPlan?.title, 'Plan p_pending');
    expect(cubit.state.activeInvoice?.invoiceNumber, 'INV-100');
    expect(cubit.state.actionSuccessMessage, isNotNull);
  });

  test('requestModification & declinePlan update selectedPlan and plans list',
      () async {
    when(() => repo.getTreatmentPlans(
          childId: any(named: 'childId'),
          status: any(named: 'status'),
        )).thenAnswer((_) async => Ok([
          _makePlan('p_1', TreatmentPlanStatus.pendingReview),
        ]));
    await cubit.loadPlans();

    when(() => repo.requestModification(
          planId: 'p_1',
          reason: 'School pickup',
          requestedChanges: 'Move to 16:00',
        )).thenAnswer((_) async => Ok(
          _makePlan('p_1', TreatmentPlanStatus.modificationRequested).copyWith(
            motherModificationRequest: 'Move to 16:00',
          ),
        ));
    when(() => repo.getTreatmentPlanById('p_1'))
        .thenAnswer((_) async => const Err(ServerFailure('skip')));

    final modOk = await cubit.requestModification(
      planId: 'p_1',
      reason: 'School pickup',
      requestedChanges: 'Move to 16:00',
    );
    expect(modOk, isTrue);
    expect(cubit.state.plans.first.status,
        TreatmentPlanStatus.modificationRequested);

    when(() => repo.declinePlan(planId: 'p_1', reason: 'Moving away'))
        .thenAnswer((_) async => Ok(
              _makePlan('p_1', TreatmentPlanStatus.declined).copyWith(
                cancellationReason: 'Moving away',
              ),
            ));

    final decOk = await cubit.declinePlan(planId: 'p_1', reason: 'Moving away');
    expect(decOk, isTrue);
    expect(cubit.state.selectedPlan?.status, TreatmentPlanStatus.declined);
    expect(cubit.state.plans.first.status, TreatmentPlanStatus.declined);
  });

  test('loadInvoice & payPlan activate plan and mark invoice paid', () async {
    final paymentPending = _makePlan(
      'p_pending',
      TreatmentPlanStatus.pendingPayment,
      invoice: sampleUnpaidInvoice,
    );
    when(() => repo.getTreatmentPlanById('p_pending'))
        .thenAnswer((_) async => Ok(paymentPending));
    when(() => repo.getPlanInvoice('p_pending'))
        .thenAnswer((_) async => const Ok(sampleUnpaidInvoice));

    await cubit.loadInvoice('p_pending');
    expect(cubit.state.activeInvoice?.isPaid, isFalse);

    const paidInvoice = TreatmentInvoice(
      id: 'inv-1',
      invoiceNumber: 'INV-100',
      treatmentPlanId: 'p_pending',
      sessionCount: 2,
      sessionFee: 300,
      subtotal: 600,
      discount: 0,
      totalAmount: 600,
      currency: 'EGP',
      status: 'PAID',
      paymentStatus: 'PAID',
    );
    final activePlan = _makePlan(
      'p_pending',
      TreatmentPlanStatus.active,
      invoice: paidInvoice,
    );
    when(() => repo.payPlan(
          planId: 'p_pending',
          paymentMethod: 'VODAFONE_CASH',
          transactionReference: 'TX-123',
        )).thenAnswer((_) async => Ok(activePlan));
    when(() => repo.getTreatmentPlanById('p_pending'))
        .thenAnswer((_) async => Ok(activePlan));
    when(() => repo.getPlanInvoice('p_pending'))
        .thenAnswer((_) async => const Ok(paidInvoice));

    final ok = await cubit.payPlan(
      planId: 'p_pending',
      paymentMethod: 'VODAFONE_CASH',
      transactionReference: 'TX-123',
    );

    expect(ok, isTrue);
    expect(cubit.state.selectedPlan?.status, TreatmentPlanStatus.active);
    expect(cubit.state.activeInvoice?.isPaid, isTrue);
  });

  test('payPlan surfaces ValidationFailure without crashing', () async {
    when(() => repo.payPlan(
          planId: 'p_bad',
          paymentMethod: 'CARD',
          transactionReference: 'TX-000',
        )).thenAnswer(
      (_) async => const Err(ValidationFailure('Invoice already paid')),
    );

    final ok = await cubit.payPlan(
      planId: 'p_bad',
      paymentMethod: 'CARD',
      transactionReference: 'TX-000',
    );

    expect(ok, isFalse);
    expect(cubit.state.isSubmittingAction, isFalse);
    expect(cubit.state.errorMessage, 'Invoice already paid');
  });
}
