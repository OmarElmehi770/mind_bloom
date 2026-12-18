import 'package:equatable/equatable.dart';
import '../../domain/entities/community_post.dart';

enum CommunityStatus { initial, loading, success, failure }

class CommunityState extends Equatable {
  const CommunityState({
    this.status = CommunityStatus.initial,
    this.posts = const [],
    this.selectedPost,
    this.selectedHashtag = 'All',
    this.selectedType,
    this.searchQuery = '',
    this.errorMessage,
    this.lastCreatedPost,
  });

  final CommunityStatus status;
  final List<CommunityPost> posts;
  final CommunityPost? selectedPost;
  final String selectedHashtag; // 'All', '#SpeechDelay', '#SensoryPlay', '#Toddlers', '#SleepRoutine'
  final PostType? selectedType;
  final String searchQuery;
  final String? errorMessage;
  final CommunityPost? lastCreatedPost;

  CommunityState copyWith({
    CommunityStatus? status,
    List<CommunityPost>? posts,
    CommunityPost? selectedPost,
    String? selectedHashtag,
    PostType? selectedType,
    bool clearType = false,
    String? searchQuery,
    String? errorMessage,
    CommunityPost? lastCreatedPost,
  }) =>
      CommunityState(
        status: status ?? this.status,
        posts: posts ?? this.posts,
        selectedPost: selectedPost ?? this.selectedPost,
        selectedHashtag: selectedHashtag ?? this.selectedHashtag,
        selectedType: clearType ? null : (selectedType ?? this.selectedType),
        searchQuery: searchQuery ?? this.searchQuery,
        errorMessage: errorMessage,
        lastCreatedPost: lastCreatedPost,
      );

  @override
  List<Object?> get props => [
        status,
        posts,
        selectedPost,
        selectedHashtag,
        selectedType,
        searchQuery,
        errorMessage,
        lastCreatedPost,
      ];
}
