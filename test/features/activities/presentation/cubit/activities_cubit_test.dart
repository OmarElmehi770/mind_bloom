import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/core/utils/age_calculator.dart';
import 'package:mommies_groub/features/activities/domain/entities/activity_entities.dart';
import 'package:mommies_groub/features/activities/domain/repositories/activities_repository.dart';
import 'package:mommies_groub/features/activities/presentation/cubit/activities_cubit.dart';

class MockActivitiesRepository extends Mock implements ActivitiesRepository {}

void main() {
  late MockActivitiesRepository mockRepo;
  late ActivitiesCubit cubit;

  const testArticle = ExploreArticle(
    id: 'a1',
    title: 'Managing Toddler Meltdowns',
    summary: 'Practical sensory co-regulation tips',
    category: 'Emotional Regulation',
    targetAgeBand: AgeBand.toddler,
    readTimeMinutes: 4,
    isVideo: false,
    body: 'Body text here...',
    isBookmarked: false,
  );

  final testTask = ActivityTask(
    id: 't1',
    childId: 'c_1',
    title: 'Daily Peek-a-boo Routine',
    source: 'AI Suggested',
    assignedBy: 'Bloom AI',
    instructions: 'Practice 5 mins before bedtime',
    category: 'Communication',
    dueDate: DateTime(2026, 3, 1),
    isCompleted: false,
  );

  setUp(() {
    mockRepo = MockActivitiesRepository();
    cubit = ActivitiesCubit(mockRepo);
  });

  tearDown(() {
    cubit.close();
  });

  test('initial state has index 0 and empty lists', () {
    expect(cubit.state.currentTabIndex, 0);
    expect(cubit.state.articles, isEmpty);
    expect(cubit.state.tasks, isEmpty);
  });

  test('load populates articles and tasks', () async {
    when(() => mockRepo.getArticles()).thenAnswer((_) async => const Ok([testArticle]));
    when(() => mockRepo.getTasksForChild('c_1')).thenAnswer((_) async => Ok([testTask]));

    await cubit.load(childId: 'c_1', childAgeBand: AgeBand.toddler);

    expect(cubit.state.status, ActivitiesStatus.loaded);
    expect(cubit.state.articles.length, 1);
    expect(cubit.state.tasks.length, 1);
    expect(cubit.state.pendingTasksCount, 1);
  });

  test('toggleBookmark updates article in state', () async {
    when(() => mockRepo.getArticles()).thenAnswer((_) async => const Ok([testArticle]));
    when(() => mockRepo.getTasksForChild('c_1')).thenAnswer((_) async => Ok([testTask]));
    when(() => mockRepo.toggleArticleBookmark('a1'))
        .thenAnswer((_) async => Ok(testArticle.copyWith(isBookmarked: true)));

    await cubit.load(childId: 'c_1');
    await cubit.toggleBookmark('a1');

    expect(cubit.state.articles.first.isBookmarked, isTrue);
  });

  test('markTaskCompleted updates task in state', () async {
    when(() => mockRepo.getArticles()).thenAnswer((_) async => const Ok([testArticle]));
    when(() => mockRepo.getTasksForChild('c_1')).thenAnswer((_) async => Ok([testTask]));
    when(() => mockRepo.markTaskComplete(taskId: 't1', childId: 'c_1'))
        .thenAnswer((_) async => Ok(testTask.copyWith(isCompleted: true)));

    await cubit.load(childId: 'c_1');
    await cubit.markTaskCompleted('t1', 'c_1');

    expect(cubit.state.tasks.first.isCompleted, isTrue);
    expect(cubit.state.pendingTasksCount, 0);
  });
}
