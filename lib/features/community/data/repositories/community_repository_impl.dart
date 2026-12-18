import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../notifications/domain/repositories/notifications_repository.dart';
import '../../domain/entities/community_post.dart';
import '../../domain/repositories/community_repository.dart';
import '../../domain/services/community_safety_filter.dart';
import '../datasources/community_remote_data_source.dart';
import '../models/community_models.dart';

class CommunityRepositoryImpl implements CommunityRepository {
  CommunityRepositoryImpl(
    this._dataSource, {
    this.safetyFilter = const CommunitySafetyFilter(),
    this.notificationsRepository,
  });

  final CommunityRemoteDataSource _dataSource;
  final CommunitySafetyFilter safetyFilter;
  final NotificationsRepository? notificationsRepository;

  @override
  Future<Result<List<CommunityPost>>> getPosts({
    String? hashtag,
    PostType? type,
    String? query,
  }) async {
    try {
      final models = await _dataSource.getPosts(
        hashtag: hashtag,
        type: type,
        query: query,
      );
      return Ok(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Err(ServerFailure('Failed to load community posts: $e'));
    }
  }

  @override
  Future<Result<CommunityPost>> getPostById(String id) async {
    try {
      final model = await _dataSource.getPostById(id);
      if (model == null) {
        return const Err(NotFoundFailure('Community post not found'));
      }
      return Ok(model.toEntity());
    } catch (e) {
      return Err(ServerFailure('Failed to load post: $e'));
    }
  }

  @override
  Future<Result<CommunityPost>> createPost({
    required String title,
    required String body,
    required PostType type,
    required List<String> hashtags,
    required bool isAnonymous,
    required String authorName,
  }) async {
    try {
      // 1. AI Community Safety Check (FR-21)
      final safetyCheck = safetyFilter.evaluate(title: title, body: body);

      if (safetyCheck.isBlocked) {
        return Err(ValidationFailure(
          safetyCheck.reason ?? 'Post violated safety standards and was blocked.',
        ));
      }

      final now = DateTime.now();
      final postModel = CommunityPostModel(
        id: 'post_${now.millisecondsSinceEpoch}',
        authorId: isAnonymous ? 'u_anon' : 'u_current_mother',
        authorName: isAnonymous ? 'Anonymous Mother' : authorName,
        isAnonymous: isAnonymous,
        type: type,
        title: title,
        body: body,
        hashtags: hashtags,
        createdAt: now,
        likesCount: 0,
        isLikedByMe: false,
        status: safetyCheck.status,
        replies: const [],
      );

      final saved = await _dataSource.createPost(postModel);

      // If pending moderation, add notification for transparency
      if (safetyCheck.isPendingReview) {
        notificationsRepository?.addNotification(
          title: 'Post Under Specialist Review',
          message:
              'Your post "$title" was submitted for moderator review regarding medical claims.',
          type: NotificationType.community,
          targetRoute: '/community',
        );
      }

      return Ok(saved.toEntity());
    } catch (e) {
      return Err(ServerFailure('Failed to publish post: $e'));
    }
  }

  @override
  Future<Result<CommunityPost>> toggleLikePost(String id) async {
    try {
      final model = await _dataSource.getPostById(id);
      if (model == null) {
        return const Err(NotFoundFailure('Post not found'));
      }

      final willLike = !model.isLikedByMe;
      final newCount = willLike ? model.likesCount + 1 : (model.likesCount > 0 ? model.likesCount - 1 : 0);

      final updated = CommunityPostModel(
        id: model.id,
        authorId: model.authorId,
        authorName: model.authorName,
        isAnonymous: model.isAnonymous,
        type: model.type,
        title: model.title,
        body: model.body,
        hashtags: model.hashtags,
        createdAt: model.createdAt,
        likesCount: newCount,
        isLikedByMe: willLike,
        status: model.status,
        replies: model.replies,
      );

      final saved = await _dataSource.updatePost(updated);
      return Ok(saved.toEntity());
    } catch (e) {
      return Err(ServerFailure('Failed to update like: $e'));
    }
  }

  @override
  Future<Result<CommunityPost>> addReply({
    required String postId,
    required String body,
    required String authorName,
  }) async {
    try {
      final model = await _dataSource.getPostById(postId);
      if (model == null) {
        return const Err(NotFoundFailure('Post not found'));
      }

      final now = DateTime.now();
      final newReply = PostReplyModel(
        id: 'rep_${now.millisecondsSinceEpoch}',
        authorId: 'u_current_mother',
        authorName: authorName,
        isSpecialist: false,
        specialistTitle: null,
        body: body,
        createdAt: now,
        helpfulVotes: 0,
        isMarkedHelpful: false,
      );

      final updatedReplies = [...model.replies, newReply];
      final updated = CommunityPostModel(
        id: model.id,
        authorId: model.authorId,
        authorName: model.authorName,
        isAnonymous: model.isAnonymous,
        type: model.type,
        title: model.title,
        body: model.body,
        hashtags: model.hashtags,
        createdAt: model.createdAt,
        likesCount: model.likesCount,
        isLikedByMe: model.isLikedByMe,
        status: model.status,
        replies: updatedReplies,
      );

      final saved = await _dataSource.updatePost(updated);

      notificationsRepository?.addNotification(
        title: 'New Reply Added',
        message: 'Your reply was published on "${model.title}".',
        type: NotificationType.community,
        targetRoute: '/community/post/${model.id}',
      );

      return Ok(saved.toEntity());
    } catch (e) {
      return Err(ServerFailure('Failed to add reply: $e'));
    }
  }

  @override
  Future<Result<CommunityPost>> toggleHelpfulReply({
    required String postId,
    required String replyId,
  }) async {
    try {
      final model = await _dataSource.getPostById(postId);
      if (model == null) {
        return const Err(NotFoundFailure('Post not found'));
      }

      final updatedReplies = model.replies.map((reply) {
        if (reply.id == replyId) {
          final willHelpful = !reply.isMarkedHelpful;
          final newVotes = willHelpful ? reply.helpfulVotes + 1 : (reply.helpfulVotes > 0 ? reply.helpfulVotes - 1 : 0);
          return PostReplyModel(
            id: reply.id,
            authorId: reply.authorId,
            authorName: reply.authorName,
            isSpecialist: reply.isSpecialist,
            specialistTitle: reply.specialistTitle,
            body: reply.body,
            createdAt: reply.createdAt,
            helpfulVotes: newVotes,
            isMarkedHelpful: willHelpful,
          );
        }
        return reply;
      }).toList();

      final updated = CommunityPostModel(
        id: model.id,
        authorId: model.authorId,
        authorName: model.authorName,
        isAnonymous: model.isAnonymous,
        type: model.type,
        title: model.title,
        body: model.body,
        hashtags: model.hashtags,
        createdAt: model.createdAt,
        likesCount: model.likesCount,
        isLikedByMe: model.isLikedByMe,
        status: model.status,
        replies: updatedReplies,
      );

      final saved = await _dataSource.updatePost(updated);
      return Ok(saved.toEntity());
    } catch (e) {
      return Err(ServerFailure('Failed to vote helpful: $e'));
    }
  }

  @override
  Future<Result<void>> reportPost({
    required String postId,
    required String reason,
  }) async {
    // Simulated report receipt
    return const Ok(null);
  }

  @override
  Future<Result<void>> deletePost(String postId) async {
    try {
      await _dataSource.deletePost(postId);
      return const Ok(null);
    } catch (e) {
      return Err(ServerFailure('Failed to delete post: $e'));
    }
  }
}
