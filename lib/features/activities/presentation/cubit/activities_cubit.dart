import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../../../core/utils/age_calculator.dart';
import '../../domain/entities/activity_entities.dart';
import '../../domain/repositories/activities_repository.dart';

enum ActivitiesStatus { initial, loading, loaded, failure }

class ActivitiesState extends Equatable {
  const ActivitiesState({
    this.status = ActivitiesStatus.initial,
    this.currentTabIndex = 0,
    this.articles = const [],
    this.tasks = const [],
    this.selectedArticleCategory = 'All',
    this.filterAgeBand,
    this.errorMessage,
  });

  final ActivitiesStatus status;
  final int currentTabIndex; // 0: Explore, 1: Assess, 2: My Activities
  final List<ExploreArticle> articles;
  final List<ActivityTask> tasks;
  final String selectedArticleCategory;
  final AgeBand? filterAgeBand;
  final String? errorMessage;

  List<ExploreArticle> get filteredArticles {
    var result = articles;
    if (filterAgeBand != null) {
      result = result.where((a) => a.targetAgeBand == filterAgeBand).toList();
    }
    if (selectedArticleCategory != 'All') {
      result = result.where((a) => a.category == selectedArticleCategory).toList();
    }
    return result;
  }

  int get pendingTasksCount => tasks.where((t) => !t.isCompleted).length;

  ActivitiesState copyWith({
    ActivitiesStatus? status,
    int? currentTabIndex,
    List<ExploreArticle>? articles,
    List<ActivityTask>? tasks,
    String? selectedArticleCategory,
    AgeBand? filterAgeBand,
    bool clearAgeFilter = false,
    String? errorMessage,
  }) =>
      ActivitiesState(
        status: status ?? this.status,
        currentTabIndex: currentTabIndex ?? this.currentTabIndex,
        articles: articles ?? this.articles,
        tasks: tasks ?? this.tasks,
        selectedArticleCategory: selectedArticleCategory ?? this.selectedArticleCategory,
        filterAgeBand: clearAgeFilter ? null : (filterAgeBand ?? this.filterAgeBand),
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [
        status,
        currentTabIndex,
        articles,
        tasks,
        selectedArticleCategory,
        filterAgeBand,
        errorMessage,
      ];
}

class ActivitiesCubit extends Cubit<ActivitiesState> {
  ActivitiesCubit(this._repo) : super(const ActivitiesState());

  final ActivitiesRepository _repo;

  void selectTab(int index) {
    emit(state.copyWith(currentTabIndex: index));
  }

  void filterCategory(String category) {
    emit(state.copyWith(selectedArticleCategory: category));
  }

  void filterAgeBand(AgeBand? band) {
    if (band == null) {
      emit(state.copyWith(clearAgeFilter: true));
    } else {
      emit(state.copyWith(filterAgeBand: band));
    }
  }

  Future<void> load({required String childId, AgeBand? childAgeBand}) async {
    emit(state.copyWith(status: ActivitiesStatus.loading, filterAgeBand: childAgeBand));

    final articlesResult = await _repo.getArticles();
    final tasksResult = await _repo.getTasksForChild(childId);

    if (articlesResult is Ok<List<ExploreArticle>> && tasksResult is Ok<List<ActivityTask>>) {
      emit(state.copyWith(
        status: ActivitiesStatus.loaded,
        articles: articlesResult.data,
        tasks: tasksResult.data,
      ));
    } else {
      emit(state.copyWith(
        status: ActivitiesStatus.failure,
        errorMessage: 'Unable to load activities.',
      ));
    }
  }

  Future<void> toggleBookmark(String articleId) async {
    final result = await _repo.toggleArticleBookmark(articleId);
    if (result is Ok<ExploreArticle>) {
      final updatedArticles = state.articles.map((a) {
        return a.id == articleId ? result.data : a;
      }).toList();
      emit(state.copyWith(articles: updatedArticles));
    }
  }

  Future<bool> markTaskCompleted(String taskId, String childId) async {
    final result = await _repo.markTaskComplete(taskId: taskId, childId: childId);
    if (result is Ok<ActivityTask>) {
      final updatedTasks = state.tasks.map((t) {
        return t.id == taskId ? result.data : t;
      }).toList();
      emit(state.copyWith(tasks: updatedTasks));
      return true;
    } else if (result is Err<ActivityTask>) {
      emit(state.copyWith(errorMessage: result.failure.message));
      return false;
    }
    return false;
  }

  Future<void> recordGameCompletion({
    required String childId,
    required String gameTitle,
    required int score,
    required String description,
  }) async {
    await _repo.saveGameScore(
      childId: childId,
      gameTitle: gameTitle,
      score: score,
      description: description,
    );
  }
}
