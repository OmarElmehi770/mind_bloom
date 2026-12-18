import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/features/children/domain/entities/observation.dart';
import 'package:mommies_groub/features/children/domain/repositories/observations_repository.dart';
import 'package:mommies_groub/features/children/presentation/bloc/observations_bloc.dart';
import 'package:mommies_groub/features/children/presentation/bloc/observations_event.dart';
import 'package:mommies_groub/features/children/presentation/bloc/observations_state.dart';

class MockObservationsRepository extends Mock implements ObservationsRepository {}

void main() {
  late MockObservationsRepository mockRepo;
  late ObservationsBloc bloc;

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
    bloc = ObservationsBloc(mockRepo);
  });

  tearDown(() => bloc.close());

  test('initial state has empty observations and selectedCategory All', () {
    expect(bloc.state.status, ObservationsStatus.initial);
    expect(bloc.state.observations, isEmpty);
    expect(bloc.state.selectedCategory, 'All');
  });

  test('ObservationsLoadRequested emits loaded with observations', () async {
    when(() => mockRepo.getObservationsForChild('c_1'))
        .thenAnswer((_) async => testObservations);

    final done = bloc.stream.firstWhere((s) => s.status == ObservationsStatus.loaded);
    bloc.add(const ObservationsLoadRequested('c_1'));
    await done;

    expect(bloc.state.status, ObservationsStatus.loaded);
    expect(bloc.state.observations.length, 2);
    expect(bloc.state.filteredObservations.length, 2);
  });

  test('ObservationsCategoryFiltered filters observations properly', () async {
    when(() => mockRepo.getObservationsForChild('c_1'))
        .thenAnswer((_) async => testObservations);

    final loaded = bloc.stream.firstWhere((s) => s.status == ObservationsStatus.loaded);
    bloc.add(const ObservationsLoadRequested('c_1'));
    await loaded;

    final filtered = bloc.stream.first;
    bloc.add(const ObservationsCategoryFiltered('Sensory'));
    await filtered;

    expect(bloc.state.selectedCategory, 'Sensory');
    expect(bloc.state.filteredObservations.length, 1);
    expect(bloc.state.filteredObservations.first.id, 'o1');
  });

  test('ObservationAdded adds new item to list', () async {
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
        )).thenAnswer((_) async => newObs);

    final added = bloc.stream.first;
    bloc.add(const ObservationAdded(
      childId: 'c_1',
      category: 'Behavioral',
      note: 'Smiled back during peek-a-boo',
    ));
    await added;

    expect(bloc.state.observations.length, 1);
    expect(bloc.state.observations.first.id, 'o3');
  });
}
