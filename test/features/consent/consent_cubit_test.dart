import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/consent/domain/entities/consent_record.dart';
import 'package:mommies_groub/features/consent/domain/repositories/consent_repository.dart';
import 'package:mommies_groub/features/consent/presentation/cubit/consent_cubit.dart';
import 'package:mommies_groub/features/consent/presentation/cubit/consent_state.dart';

class MockConsentRepository extends Mock implements ConsentRepository {}

void main() {
  late MockConsentRepository mockRepository;
  late ConsentCubit cubit;

  final sampleConsent = ConsentRecord(
    id: 'cns_1',
    childId: 'c_adam',
    childName: 'Adam',
    specialistId: 'spec_1',
    specialistName: 'Dr. Mona El-Sayed',
    specialistTitle: 'Senior Speech-Language Pathologist',
    specialistAvatarInitials: 'ME',
    isGranted: true,
    scope: const ['milestones', 'diary'],
    grantedAt: DateTime.parse('2026-11-20 10:00:00'),
    auditLog: [
      ConsentAuditEntry(
        id: 'aud_1',
        action: 'GRANTED',
        timestamp: DateTime.parse('2026-11-20 10:00:00'),
        details: 'Initial booking consent granted for milestones and diary.',
      ),
    ],
  );

  setUp(() {
    mockRepository = MockConsentRepository();
    cubit = ConsentCubit(mockRepository);
  });

  tearDown(() => cubit.close());

  group('ConsentCubit', () {
    test('initial state has empty consents and initial status', () {
      expect(cubit.state.status, ConsentStatus.initial);
      expect(cubit.state.consents, isEmpty);
      expect(cubit.state.activeConsentsCount, 0);
      expect(cubit.state.revokedConsentsCount, 0);
    });

    test('loadConsents emits success with consent list', () async {
      when(() => mockRepository.getConsents(childId: any(named: 'childId')))
          .thenAnswer((_) async => Ok([sampleConsent]));

      await cubit.loadConsents();

      expect(cubit.state.status, ConsentStatus.success);
      expect(cubit.state.consents.length, 1);
      expect(cubit.state.activeConsentsCount, 1);
      expect(cubit.state.revokedConsentsCount, 0);
    });

    test('revokeConsent updates consent status to revoked and appends audit', () async {
      final revokedConsent = sampleConsent.copyWith(
        isGranted: false,
        revokedAt: DateTime.parse('2026-11-21 12:00:00'),
        auditLog: [
          ...sampleConsent.auditLog,
          ConsentAuditEntry(
            id: 'aud_2',
            action: 'REVOKED',
            timestamp: DateTime.parse('2026-11-21 12:00:00'),
            details: 'Mother requested clinical access lockdown.',
          ),
        ],
      );

      when(() => mockRepository.getConsents(childId: any(named: 'childId')))
          .thenAnswer((_) async => Ok([sampleConsent]));
      when(() => mockRepository.revokeConsent(
            consentId: 'cns_1',
            reason: 'Mother requested clinical access lockdown.',
          )).thenAnswer((_) async => Ok(revokedConsent));

      await cubit.loadConsents();
      final result = await cubit.revokeConsent(
        consentId: 'cns_1',
        reason: 'Mother requested clinical access lockdown.',
      );

      expect(result, isTrue);
      expect(cubit.state.consents.first.isGranted, isFalse);
      expect(cubit.state.revokedConsentsCount, 1);
      expect(cubit.state.activeConsentsCount, 0);
      expect(cubit.state.consents.first.auditLog.length, 2);
    });

    test('grantConsent restores access for specialist', () async {
      final restoredConsent = sampleConsent.copyWith(
        isGranted: true,
      );

      when(() => mockRepository.getConsents(childId: any(named: 'childId')))
          .thenAnswer((_) async => Ok([sampleConsent]));
      when(() => mockRepository.grantConsent(
            consentId: 'cns_1',
            scope: any(named: 'scope'),
          )).thenAnswer((_) async => Ok(restoredConsent));

      await cubit.loadConsents();
      final result = await cubit.grantConsent(consentId: 'cns_1');

      expect(result, isTrue);
      expect(cubit.state.consents.first.isGranted, isTrue);
    });

    test('updateScope modifies sharing scope', () async {
      final updatedScopeConsent = sampleConsent.copyWith(
        scope: const ['milestones', 'diary', 'assessments'],
      );

      when(() => mockRepository.getConsents(childId: any(named: 'childId')))
          .thenAnswer((_) async => Ok([sampleConsent]));
      when(() => mockRepository.updateConsentScope(
            consentId: 'cns_1',
            scope: const ['milestones', 'diary', 'assessments'],
          )).thenAnswer((_) async => Ok(updatedScopeConsent));

      await cubit.loadConsents();
      final result = await cubit.updateScope(
        consentId: 'cns_1',
        scope: const ['milestones', 'diary', 'assessments'],
      );

      expect(result, isTrue);
      expect(cubit.state.consents.first.scope, contains('assessments'));
    });

    test('filterByChild updates filteredConsents view', () async {
      final consentAdam = sampleConsent;
      final consentYara = ConsentRecord(
        id: 'cns_2',
        childId: 'c_yara',
        childName: 'Yara',
        specialistId: sampleConsent.specialistId,
        specialistName: sampleConsent.specialistName,
        specialistTitle: sampleConsent.specialistTitle,
        specialistAvatarInitials: sampleConsent.specialistAvatarInitials,
        isGranted: true,
        scope: sampleConsent.scope,
        grantedAt: sampleConsent.grantedAt,
      );

      when(() => mockRepository.getConsents(childId: any(named: 'childId')))
          .thenAnswer((_) async => Ok([consentAdam, consentYara]));

      await cubit.loadConsents();
      expect(cubit.state.filteredConsents.length, 2);

      cubit.filterByChild('c_adam');
      expect(cubit.state.filteredConsents.length, 1);
      expect(cubit.state.filteredConsents.first.childName, 'Adam');

      cubit.filterByChild('all');
      expect(cubit.state.filteredConsents.length, 2);
    });
  });
}
