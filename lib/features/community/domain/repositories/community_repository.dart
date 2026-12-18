import '../../../../core/result/result.dart';
import '../entities/community_post.dart';

abstract interface class CommunityRepository {
  Future<Result<List<CommunityPost>>> getPosts({
    String? hashtag,
    PostType? type,
    String? query,
  });

  Future<Result<CommunityPost>> getPostById(String id);

  Future<Result<CommunityPost>> createPost({
    required String title,
    required String body,
    required PostType type,
    required List<String> hashtags,
    required bool isAnonymous,
    required String authorName,
  });

  Future<Result<CommunityPost>> toggleLikePost(String id);

  Future<Result<CommunityPost>> addReply({
    required String postId,
    required String body,
    required String authorName,
  });

  Future<Result<CommunityPost>> toggleHelpfulReply({
    required String postId,
    required String replyId,
  });

  Future<Result<void>> reportPost({
    required String postId,
    required String reason,
  });

  Future<Result<void>> deletePost(String postId);
}
