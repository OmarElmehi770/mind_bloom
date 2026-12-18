import '../../../../core/result/result.dart';
import '../../../../core/utils/age_calculator.dart';
import '../entities/activity_entities.dart';

abstract interface class ActivitiesRepository {
  Future<Result<List<ExploreArticle>>> getArticles({AgeBand? ageBand});
  Future<Result<ExploreArticle>> toggleArticleBookmark(String articleId);
  Future<Result<List<ActivityTask>>> getTasksForChild(String childId);
  Future<Result<ActivityTask>> markTaskComplete({required String taskId, required String childId});
  Future<Result<void>> saveGameScore({
    required String childId,
    required String gameTitle,
    required int score,
    required String description,
  });
}
