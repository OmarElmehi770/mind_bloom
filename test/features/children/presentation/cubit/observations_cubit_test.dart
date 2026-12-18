import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/children/domain/entities/observation.dart';
import 'package:mommies_groub/features/children/domain/repositories/observations_repository.dart';
import 'package:mommies_groub/features/children/presentation/cubit/observations_cubit.dart';

class MockObservationsRepository extends Mock implements ObservationsRepository {}

void main() {
  late MockObservationsRepository mockRepo;
  late ObservationsCubit cubit;

  final testObservations = [
    Observation(
      id: 'o1',
      childId: 'c_1',
      category: 'Sensory',
      note: 'Reacted strongly to blender sound',
      createdAt: DateTime(2026, 2, 1),
    ),
    Observation(
      id: 'o2',
      childId: 'c_1',
      category: 'Sleep',
      note: 'Woke up twice after midnight',
      createdAt: DateTime(2026, 2, 2),
    ),
  ];

  setUp(() {
    mockRepo = MockObservationsRepository();
    cubit = ObservationsCubit(mockRepo);
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state has empty observations and selectedCategory All', () {
    expect(cubit.state.status, ObservationsStatus.initial);
    expect(cubit.state.observations, isEmpty);
    expect(cubit.state.selectedCategory, 'All');
  });

  test('load emits loaded with observations', () async {
    when(() => mockRepo.getObservationsForChild('c_1'))
        .thenAnswer((_) async => Ok(testObservations));

    await cubit.load('c_1');

    expect(cubit.state.status, ObservationsStatus.loaded);
    expect(cubit.state.observations.length, 2);
    expect(cubit.state.filteredObservations.length, 2);
  });

  test('filterCategory filters observations properly', () async {
    when(() => mockRepo.getObservationsForChild('c_1'))
        .thenAnswer((_) async => Ok(testObservations));

    await cubit.load('c_1');
    cubit.filterCategory('Sensory');

    expect(cubit.state.selectedCategory, 'Sensory');
    expect(cubit.state.filteredObservations.length, 1);
    expect(cubit.state.filteredObservations.first.id, 'o1');
  });

  test('addObservation adds new item to list', () async {
    final newObs = Observation(
      id: 'o3',
      childId: 'c_1',
      category: 'Behavioral',
      note: 'Smiled back during peek-a-boo',
      createdAt: DateTime(2026, 2, 3),
    );

    when(() => mockRepo.addObservation(
          childId: 'c_1',
          category: 'Behavioral',
          note: 'Smiled back during peek-a-boo',
        )).thenAnswer((_) async => Ok(newObs));

    await cubit.addObservation(
      childId: 'c_1',
      category: 'Behavioral',
      note: 'Smiled back during peek-a-boo',
    );

    expect(cubit.state.observations.length, 1);
    expect(cubit.state.observations.first.id, 'o3');
  });
}
