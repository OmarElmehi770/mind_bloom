import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/specialists/domain/entities/specialist.dart';
import 'package:mommies_groub/features/specialists/domain/repositories/specialists_repository.dart';
import 'package:mommies_groub/features/specialists/presentation/cubit/specialists_cubit.dart';
import 'package:mommies_groub/features/specialists/presentation/cubit/specialists_state.dart';

class MockSpecialistsRepository extends Mock implements SpecialistsRepository {}

void main() {
  late MockSpecialistsRepository mockRepository;
  late SpecialistsCubit cubit;

  final sampleSpecialist = Specialist(
    id: 'spec_1',
    name: 'Dr. Mona El-Sayed',
    title: 'Senior Speech-Language Pathologist',
    specialty: 'Speech & Language',
    bio: 'Experienced pediatric speech pathologist in Cairo.',
    avatarInitials: 'ME',
    yearsExperience: 14,
    rating: 4.9,
    reviewCount: 38,
    isVerified: true,
    languages: const ['Arabic', 'English'],
    sessionFormats: const ['telehealth', 'in_person'],
    clinicLocation: 'New Cairo, Egypt',
    feeEgp: 650,
    nextAvailable: 'Today',
    availableSlots: [
      SpecialistSlot(
        id: 'slot_1',
        dateTime: DateTime.parse('2026-11-23 10:00:00'),
        format: 'telehealth',
      ),
    ],
    reviews: const [],
  );

  setUp(() {
    mockRepository = MockSpecialistsRepository();
    cubit = SpecialistsCubit(mockRepository);
  });

  tearDown(() => cubit.close());

  group('SpecialistsCubit', () {
    test('initial state has initial status and default filter values', () {
      expect(cubit.state.status, SpecialistsStatus.initial);
      expect(cubit.state.specialists, isEmpty);
      expect(cubit.state.query, isEmpty);
      expect(cubit.state.selectedSpecialty, 'All');
      expect(cubit.state.selectedFormat, 'all');
    });

    test('loadSpecialists emits success when repository succeeds', () async {
      when(() => mockRepository.getSpecialists(
            query: any(named: 'query'),
            specialty: any(named: 'specialty'),
            format: any(named: 'format'),
            maxFee: any(named: 'maxFee'),
          )).thenAnswer((_) async => Ok([sampleSpecialist]));

      await cubit.loadSpecialists();

      expect(cubit.state.status, SpecialistsStatus.success);
      expect(cubit.state.specialists.length, 1);
      expect(cubit.state.specialists.first.name, 'Dr. Mona El-Sayed');
    });

    test('search updates query and triggers reload', () async {
      when(() => mockRepository.getSpecialists(
            query: any(named: 'query'),
            specialty: any(named: 'specialty'),
            format: any(named: 'format'),
            maxFee: any(named: 'maxFee'),
          )).thenAnswer((_) async => Ok([sampleSpecialist]));

      cubit.search('Mona');

      expect(cubit.state.query, 'Mona');
      verify(() => mockRepository.getSpecialists(
            query: 'Mona',
            specialty: any(named: 'specialty'),
            format: any(named: 'format'),
            maxFee: any(named: 'maxFee'),
          )).called(1);
    });

    test('filterSpecialty sets specialty and triggers reload', () async {
      when(() => mockRepository.getSpecialists(
            query: any(named: 'query'),
            specialty: any(named: 'specialty'),
            format: any(named: 'format'),
            maxFee: any(named: 'maxFee'),
          )).thenAnswer((_) async => Ok([sampleSpecialist]));

      cubit.filterSpecialty('Speech & Language');

      expect(cubit.state.selectedSpecialty, 'Speech & Language');
      verify(() => mockRepository.getSpecialists(
            query: any(named: 'query'),
            specialty: 'Speech & Language',
            format: any(named: 'format'),
            maxFee: any(named: 'maxFee'),
          )).called(1);
    });

    test('filterFormat sets format and triggers reload', () async {
      when(() => mockRepository.getSpecialists(
            query: any(named: 'query'),
            specialty: any(named: 'specialty'),
            format: any(named: 'format'),
            maxFee: any(named: 'maxFee'),
          )).thenAnswer((_) async => Ok([sampleSpecialist]));

      cubit.filterFormat('telehealth');

      expect(cubit.state.selectedFormat, 'telehealth');
      verify(() => mockRepository.getSpecialists(
            query: any(named: 'query'),
            specialty: any(named: 'specialty'),
            format: 'telehealth',
            maxFee: any(named: 'maxFee'),
          )).called(1);
    });

    test('resetFilters clears all filters', () async {
      when(() => mockRepository.getSpecialists(
            query: any(named: 'query'),
            specialty: any(named: 'specialty'),
            format: any(named: 'format'),
            maxFee: any(named: 'maxFee'),
          )).thenAnswer((_) async => Ok([sampleSpecialist]));

      cubit.filterFormat('telehealth');
      cubit.resetFilters();

      expect(cubit.state.selectedFormat, 'all');
      expect(cubit.state.query, isEmpty);
      expect(cubit.state.selectedSpecialty, 'All');
    });
  });
}
