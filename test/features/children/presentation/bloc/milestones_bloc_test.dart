import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/features/children/domain/entities/milestone.dart';
import 'package:mommies_groub/features/children/domain/repositories/milestones_repository.dart';
import 'package:mommies_groub/features/children/presentation/bloc/milestones_bloc.dart';
import 'package:mommies_groub/features/children/presentation/bloc/milestones_event.dart';
import 'package:mommies_groub/features/children/presentation/bloc/milestones_state.dart';

class MockMilestonesRepository extends Mock implements MilestonesRepository {}

void main() {
  late MockMilestonesRepository mockRepo;
  late MilestonesBloc bloc;

  const testMilestones = [
    Milestone(
      id: 'm1',
      ageBand: AgeBand.toddler,
      domain: MilestoneDomain.physical,
      title: 'Walks independently',
      description: 'Takes steps without support',
      isCompleted: true,
    ),
    Milestone(
      id: 'm2',
      ageBand: AgeBand.toddler,
      domain: MilestoneDomain.speech,
      title: 'Says 10+ words',
      description: 'Uses single words consistently',
      isCompleted: false,
    ),
  ];

  setUp(() {
    mockRepo = MockMilestonesRepository();
    bloc = MilestonesBloc(mockRepo);
  });

  tearDown(() => bloc.close());

  test('initial state is MilestonesStatus.initial', () {
    expect(bloc.state.status, MilestonesStatus.initial);
    expect(bloc.state.milestones, isEmpty);
  });

  test('MilestonesLoadRequested emits loaded with milestones on success', () async {
    when(() => mockRepo.getMilestonesForChild('c_1'))
        .thenAnswer((_) async => testMilestones);

    final done = bloc.stream.firstWhere((s) => s.status == MilestonesStatus.loaded);
    bloc.add(const MilestonesLoadRequested('c_1'));
    await done;

    expect(bloc.state.status, MilestonesStatus.loaded);
    expect(bloc.state.milestones.length, 2);
    expect(bloc.state.totalForAgeBand(AgeBand.toddler), 2);
    expect(bloc.state.completedForAgeBand(AgeBand.toddler), 1);
    expect(bloc.state.progressForAgeBand(AgeBand.toddler), 0.5);
  });

  test('MilestoneToggled optimistically updates and calls repo', () async {
    when(() => mockRepo.getMilestonesForChild('c_1'))
        .thenAnswer((_) async => testMilestones);
    when(() => mockRepo.toggleMilestone(
          milestoneId: 'm2',
          childId: 'c_1',
          completed: true,
        )).thenAnswer((_) async => testMilestones[1].copyWith(isCompleted: true));

    final loaded = bloc.stream.firstWhere((s) => s.status == MilestonesStatus.loaded);
    bloc.add(const MilestonesLoadRequested('c_1'));
    await loaded;

    final toggled = bloc.stream.firstWhere(
      (s) => s.milestones.any((m) => m.id == 'm2' && m.isCompleted),
    );
    bloc.add(const MilestoneToggled(
      milestoneId: 'm2',
      childId: 'c_1',
      completed: true,
    ));
    await toggled;
    await Future<void>.delayed(Duration.zero);

    final m2 = bloc.state.milestones.firstWhere((m) => m.id == 'm2');
    expect(m2.isCompleted, isTrue);
    expect(bloc.state.progressForAgeBand(AgeBand.toddler), 1.0);
    verify(() => mockRepo.toggleMilestone(
          milestoneId: 'm2',
          childId: 'c_1',
          completed: true,
        )).called(1);
  });
}
