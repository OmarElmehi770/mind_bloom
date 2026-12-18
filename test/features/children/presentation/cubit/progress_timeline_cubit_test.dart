import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/children/domain/entities/timeline_event.dart';
import 'package:mommies_groub/features/children/domain/repositories/progress_repository.dart';
import 'package:mommies_groub/features/children/presentation/cubit/progress_timeline_cubit.dart';

class MockProgressRepository extends Mock implements ProgressRepository {}

void main() {
  late MockProgressRepository mockRepo;
  late ProgressTimelineCubit cubit;

  final testEvents = [
    TimelineEvent(
      id: 'e1',
      childId: 'c_1',
      type: TimelineEventType.game,
      title: 'Memory Match',
      description: 'Completed in 8 moves',
      score: 85,
      timestamp: DateTime(2026, 2, 1),
    ),
    TimelineEvent(
      id: 'e2',
      childId: 'c_1',
      type: TimelineEventType.milestone,
      title: 'First Words',
      description: 'Said mama clearly',
      timestamp: DateTime(2026, 2, 2),
    ),
    TimelineEvent(
      id: 'e3',
      childId: 'c_1',
      type: TimelineEventType.assessment,
      title: 'Toddler 5-Q Screen',
      description: 'On track outcome',
      score: 90,
      timestamp: DateTime(2026, 2, 3),
    ),
  ];

  setUp(() {
    mockRepo = MockProgressRepository();
    cubit = ProgressTimelineCubit(mockRepo);
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state has empty events', () {
    expect(cubit.state.status, ProgressStatus.initial);
    expect(cubit.state.events, isEmpty);
  });

  test('load emits loaded and formats chartSpots properly', () async {
    when(() => mockRepo.getTimelineEventsForChild('c_1'))
        .thenAnswer((_) async => Ok(testEvents));

    await cubit.load('c_1');

    expect(cubit.state.status, ProgressStatus.loaded);
    expect(cubit.state.events.length, 3);
    // 2 events have scores (85 and 90)
    expect(cubit.state.chartSpots.length, 2);
    expect(cubit.state.chartSpots[0].y, 85);
    expect(cubit.state.chartSpots[1].y, 90);
  });

  test('filterType filters events by TimelineEventType', () async {
    when(() => mockRepo.getTimelineEventsForChild('c_1'))
        .thenAnswer((_) async => Ok(testEvents));

    await cubit.load('c_1');
    cubit.filterType(TimelineEventType.game);

    expect(cubit.state.selectedType, TimelineEventType.game);
    expect(cubit.state.filteredEvents.length, 1);
    expect(cubit.state.filteredEvents.first.id, 'e1');
  });
}
