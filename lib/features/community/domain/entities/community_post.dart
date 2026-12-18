import 'package:equatable/equatable.dart';

enum PostType { question, story, tip }

enum PostSafetyStatus { published, pendingReview, blocked }

class PostReply extends Equatable {
  const PostReply({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.isSpecialist = false,
    this.specialistTitle,
    required this.body,
    required this.createdAt,
    this.helpfulVotes = 0,
    this.isMarkedHelpful = false,
  });

  final String id;
  final String authorId;
  final String authorName;
  final bool isSpecialist;
  final String? specialistTitle;
  final String body;
  final DateTime createdAt;
  final int helpfulVotes;
  final bool isMarkedHelpful;

  PostReply copyWith({
    String? id,
    String? authorId,
    String? authorName,
    bool? isSpecialist,
    String? specialistTitle,
    String? body,
    DateTime? createdAt,
    int? helpfulVotes,
    bool? isMarkedHelpful,
  }) =>
      PostReply(
        id: id ?? this.id,
        authorId: authorId ?? this.authorId,
        authorName: authorName ?? this.authorName,
        isSpecialist: isSpecialist ?? this.isSpecialist,
        specialistTitle: specialistTitle ?? this.specialistTitle,
        body: body ?? this.body,
        createdAt: createdAt ?? this.createdAt,
        helpfulVotes: helpfulVotes ?? this.helpfulVotes,
        isMarkedHelpful: isMarkedHelpful ?? this.isMarkedHelpful,
      );

  @override
  List<Object?> get props => [
        id,
        authorId,
        authorName,
        isSpecialist,
        specialistTitle,
        body,
        createdAt,
        helpfulVotes,
        isMarkedHelpful,
      ];
}

class CommunityPost extends Equatable {
  const CommunityPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.isAnonymous = false,
    this.type = PostType.question,
    required this.title,
    required this.body,
    this.hashtags = const [],
    required this.createdAt,
    this.likesCount = 0,
    this.isLikedByMe = false,
    this.status = PostSafetyStatus.published,
    this.replies = const [],
  });

  final String id;
  final String authorId;
  final String authorName;
  final bool isAnonymous;
  final PostType type;
  final String title;
  final String body;
  final List<String> hashtags;
  final DateTime createdAt;
  final int likesCount;
  final bool isLikedByMe;
  final PostSafetyStatus status;
  final List<PostReply> replies;

  bool get hasSpecialistReply => replies.any((r) => r.isSpecialist);

  CommunityPost copyWith({
    String? id,
    String? authorId,
    String? authorName,
    bool? isAnonymous,
    PostType? type,
    String? title,
    String? body,
    List<String>? hashtags,
    DateTime? createdAt,
    int? likesCount,
    bool? isLikedByMe,
    PostSafetyStatus? status,
    List<PostReply>? replies,
  }) =>
      CommunityPost(
        id: id ?? this.id,
        authorId: authorId ?? this.authorId,
        authorName: authorName ?? this.authorName,
        isAnonymous: isAnonymous ?? this.isAnonymous,
        type: type ?? this.type,
        title: title ?? this.title,
        body: body ?? this.body,
        hashtags: hashtags ?? this.hashtags,
        createdAt: createdAt ?? this.createdAt,
        likesCount: likesCount ?? this.likesCount,
        isLikedByMe: isLikedByMe ?? this.isLikedByMe,
        status: status ?? this.status,
        replies: replies ?? this.replies,
      );

  @override
  List<Object?> get props => [
        id,
        authorId,
        authorName,
        isAnonymous,
        type,
        title,
        body,
        hashtags,
        createdAt,
        likesCount,
        isLikedByMe,
        status,
        replies,
      ];
}
