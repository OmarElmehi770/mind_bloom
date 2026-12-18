import '../../../../core/result/result.dart';
import '../../../../core/utils/age_calculator.dart';
import '../../domain/entities/activity_entities.dart';
import '../../domain/repositories/activities_repository.dart';
import '../datasources/activities_remote_data_source.dart';

class ActivitiesRepositoryImpl implements ActivitiesRepository {
  const ActivitiesRepositoryImpl(this._remote);

  final ActivitiesRemoteDataSource _remote;

  @override
  Future<Result<List<ExploreArticle>>> getArticles({AgeBand? ageBand}) => guard(() async {
        final models = await _remote.fetchArticles(ageBand: ageBand);
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<Result<ExploreArticle>> toggleArticleBookmark(String articleId) => guard(() async {
        final model = await _remote.toggleBookmark(articleId);
        return model.toEntity();
      });

  @override
  Future<Result<List<ActivityTask>>> getTasksForChild(String childId) => guard(() async {
        final models = await _remote.fetchTasks(childId);
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<Result<ActivityTask>> markTaskComplete({
    required String taskId,
    required String childId,
  }) =>
      guard(() async {
        final model = await _remote.markTaskComplete(taskId);
        return model.toEntity();
      });

  @override
  Future<Result<void>> saveGameScore({
    required String childId,
    required String gameTitle,
    required int score,
    required String description,
  }) =>
      guard(() => _remote.saveGameScore(
            childId: childId,
            gameTitle: gameTitle,
            score: score,
            description: description,
          ));
}
