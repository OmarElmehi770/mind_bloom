import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/features/children/domain/entities/milestone.dart';
import 'package:mommies_groub/features/children/domain/repositories/milestones_repository.dart';
import 'package:mommies_groub/features/children/presentation/cubit/milestones_cubit.dart';

class MockMilestonesRepository extends Mock implements MilestonesRepository {}

void main() {
  late MockMilestonesRepository mockRepo;
  late MilestonesCubit cubit;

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
    cubit = MilestonesCubit(mockRepo);
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state is MilestonesStatus.initial', () {
    expect(cubit.state.status, MilestonesStatus.initial);
    expect(cubit.state.milestones, isEmpty);
  });

  test('load emits loaded with milestones on success', () async {
    when(() => mockRepo.getMilestonesForChild('c_1'))
        .thenAnswer((_) async => const Ok(testMilestones));

    await cubit.load('c_1');

    expect(cubit.state.status, MilestonesStatus.loaded);
    expect(cubit.state.milestones.length, 2);
    expect(cubit.state.totalForAgeBand(AgeBand.toddler), 2);
    expect(cubit.state.completedForAgeBand(AgeBand.toddler), 1);
    expect(cubit.state.progressForAgeBand(AgeBand.toddler), 0.5);
  });

  test('toggleMilestone optimistically updates and calls repo', () async {
    when(() => mockRepo.getMilestonesForChild('c_1'))
        .thenAnswer((_) async => const Ok(testMilestones));
    when(() => mockRepo.toggleMilestone(
          milestoneId: 'm2',
          childId: 'c_1',
          completed: true,
        )).thenAnswer((_) async => Ok(testMilestones[1].copyWith(isCompleted: true)));

    await cubit.load('c_1');
    await cubit.toggleMilestone(
      milestoneId: 'm2',
      childId: 'c_1',
      completed: true,
    );

    final m2 = cubit.state.milestones.firstWhere((m) => m.id == 'm2');
    expect(m2.isCompleted, isTrue);
    expect(cubit.state.progressForAgeBand(AgeBand.toddler), 1.0);
    verify(() => mockRepo.toggleMilestone(
          milestoneId: 'm2',
          childId: 'c_1',
          completed: true,
        )).called(1);
  });
}
