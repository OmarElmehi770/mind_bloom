import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/community_post.dart';
import '../../domain/repositories/community_repository.dart';
import 'community_state.dart';

class CommunityCubit extends Cubit<CommunityState> {
  CommunityCubit(this._repository) : super(const CommunityState());

  final CommunityRepository _repository;

  Future<void> loadPosts() async {
    emit(state.copyWith(status: CommunityStatus.loading));

    final result = await _repository.getPosts(
      hashtag: state.selectedHashtag == 'All' ? null : state.selectedHashtag,
      type: state.selectedType,
      query: state.searchQuery,
    );

    result.when(
      success: (posts) => emit(state.copyWith(
        status: CommunityStatus.success,
        posts: posts,
      )),
      failure: (failure) => emit(state.copyWith(
        status: CommunityStatus.failure,
        errorMessage: failure.message,
      )),
    );
  }

  void filterByHashtag(String hashtag) {
    emit(state.copyWith(selectedHashtag: hashtag));
    loadPosts();
  }

  void filterByType(PostType? type) {
    if (type == null) {
      emit(state.copyWith(clearType: true));
    } else {
      emit(state.copyWith(selectedType: type));
    }
    loadPosts();
  }

  void search(String query) {
    emit(state.copyWith(searchQuery: query));
    loadPosts();
  }

  Future<void> loadPostDetail(String id) async {
    // Check in-memory list first
    final existing = state.posts.where((p) => p.id == id).firstOrNull;
    if (existing != null) {
      emit(state.copyWith(selectedPost: existing));
    }

    final result = await _repository.getPostById(id);
    result.when(
      success: (post) => emit(state.copyWith(
        selectedPost: post,
        status: CommunityStatus.success,
      )),
      failure: (failure) => emit(state.copyWith(
        errorMessage: failure.message,
      )),
    );
  }

  Future<CommunityPost?> createPost({
    required String title,
    required String body,
    required PostType type,
    required List<String> hashtags,
    required bool isAnonymous,
    required String authorName,
  }) async {
    final result = await _repository.createPost(
      title: title,
      body: body,
      type: type,
      hashtags: hashtags,
      isAnonymous: isAnonymous,
      authorName: authorName,
    );

    return result.when(
      success: (post) {
        emit(state.copyWith(
          posts: [post, ...state.posts],
          lastCreatedPost: post,
        ));
        return post;
      },
      failure: (failure) {
        emit(state.copyWith(
          errorMessage: failure.message,
        ));
        return null;
      },
    );
  }

  Future<void> toggleLike(String id) async {
    // Optimistic update
    final updatedPosts = state.posts.map((p) {
      if (p.id == id) {
        final willLike = !p.isLikedByMe;
        return p.copyWith(
          isLikedByMe: willLike,
          likesCount: willLike ? p.likesCount + 1 : (p.likesCount > 0 ? p.likesCount - 1 : 0),
        );
      }
      return p;
    }).toList();

    CommunityPost? updatedSelected = state.selectedPost;
    if (updatedSelected?.id == id) {
      final willLike = !updatedSelected!.isLikedByMe;
      updatedSelected = updatedSelected.copyWith(
        isLikedByMe: willLike,
        likesCount: willLike ? updatedSelected.likesCount + 1 : (updatedSelected.likesCount > 0 ? updatedSelected.likesCount - 1 : 0),
      );
    }

    emit(state.copyWith(
      posts: updatedPosts,
      selectedPost: updatedSelected,
    ));

    final result = await _repository.toggleLikePost(id);
    result.when(
      success: (saved) {
        // Sync with actual saved
        final confirmedPosts = state.posts.map((p) => p.id == id ? saved : p).toList();
        emit(state.copyWith(
          posts: confirmedPosts,
          selectedPost: state.selectedPost?.id == id ? saved : state.selectedPost,
        ));
      },
      failure: (_) => loadPosts(), // Revert on failure
    );
  }

  Future<bool> addReply(String postId, String body, {String authorName = 'Nour El-Din'}) async {
    final result = await _repository.addReply(
      postId: postId,
      body: body,
      authorName: authorName,
    );

    return result.when(
      success: (saved) {
        final updatedPosts = state.posts.map((p) => p.id == postId ? saved : p).toList();
        emit(state.copyWith(
          posts: updatedPosts,
          selectedPost: saved,
        ));
        return true;
      },
      failure: (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return false;
      },
    );
  }

  Future<void> toggleHelpful(String postId, String replyId) async {
    final result = await _repository.toggleHelpfulReply(
      postId: postId,
      replyId: replyId,
    );

    result.when(
      success: (saved) {
        final updatedPosts = state.posts.map((p) => p.id == postId ? saved : p).toList();
        emit(state.copyWith(
          posts: updatedPosts,
          selectedPost: saved,
        ));
      },
      failure: (failure) => emit(state.copyWith(errorMessage: failure.message)),
    );
  }

  Future<bool> deletePost(String postId) async {
    final result = await _repository.deletePost(postId);
    return result.when(
      success: (_) {
        final updated = state.posts.where((p) => p.id != postId).toList();
        emit(state.copyWith(posts: updated));
        return true;
      },
      failure: (f) {
        emit(state.copyWith(errorMessage: f.message));
        return false;
      },
    );
  }
}
