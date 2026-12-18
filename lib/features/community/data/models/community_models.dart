import '../../domain/entities/community_post.dart';

class PostReplyModel {
  const PostReplyModel({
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

  factory PostReplyModel.fromJson(Map<String, dynamic> json) {
    return PostReplyModel(
      id: json['id'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      isSpecialist: json['isSpecialist'] as bool? ?? false,
      specialistTitle: json['specialistTitle'] as String?,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      helpfulVotes: (json['helpfulVotes'] as num?)?.toInt() ?? 0,
      isMarkedHelpful: json['isMarkedHelpful'] as bool? ?? false,
    );
  }

  factory PostReplyModel.fromEntity(PostReply entity) {
    return PostReplyModel(
      id: entity.id,
      authorId: entity.authorId,
      authorName: entity.authorName,
      isSpecialist: entity.isSpecialist,
      specialistTitle: entity.specialistTitle,
      body: entity.body,
      createdAt: entity.createdAt,
      helpfulVotes: entity.helpfulVotes,
      isMarkedHelpful: entity.isMarkedHelpful,
    );
  }

  final String id;
  final String authorId;
  final String authorName;
  final bool isSpecialist;
  final String? specialistTitle;
  final String body;
  final DateTime createdAt;
  final int helpfulVotes;
  final bool isMarkedHelpful;

  PostReply toEntity() => PostReply(
        id: id,
        authorId: authorId,
        authorName: authorName,
        isSpecialist: isSpecialist,
        specialistTitle: specialistTitle,
        body: body,
        createdAt: createdAt,
        helpfulVotes: helpfulVotes,
        isMarkedHelpful: isMarkedHelpful,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'authorName': authorName,
        'isSpecialist': isSpecialist,
        'specialistTitle': specialistTitle,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'helpfulVotes': helpfulVotes,
        'isMarkedHelpful': isMarkedHelpful,
      };
}

class CommunityPostModel {
  const CommunityPostModel({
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

  factory CommunityPostModel.fromJson(Map<String, dynamic> json) {
    final typeStr = json['type'] as String? ?? 'question';
    final postType = switch (typeStr) {
      'story' => PostType.story,
      'tip' => PostType.tip,
      _ => PostType.question,
    };

    final statusStr = json['status'] as String? ?? 'published';
    final safetyStatus = switch (statusStr) {
      'pendingReview' => PostSafetyStatus.pendingReview,
      'blocked' => PostSafetyStatus.blocked,
      _ => PostSafetyStatus.published,
    };

    final rawReplies = (json['replies'] as List<dynamic>?) ?? [];
    final replies = rawReplies
        .map((r) => PostReplyModel.fromJson(Map<String, dynamic>.from(r as Map)))
        .toList();

    final rawHashtags = (json['hashtags'] as List<dynamic>?) ?? [];
    final hashtags = rawHashtags.map((h) => h.toString()).toList();

    return CommunityPostModel(
      id: json['id'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      isAnonymous: json['isAnonymous'] as bool? ?? false,
      type: postType,
      title: json['title'] as String,
      body: json['body'] as String,
      hashtags: hashtags,
      createdAt: DateTime.parse(json['createdAt'] as String),
      likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
      isLikedByMe: json['isLikedByMe'] as bool? ?? false,
      status: safetyStatus,
      replies: replies,
    );
  }

  factory CommunityPostModel.fromEntity(CommunityPost entity) {
    return CommunityPostModel(
      id: entity.id,
      authorId: entity.authorId,
      authorName: entity.authorName,
      isAnonymous: entity.isAnonymous,
      type: entity.type,
      title: entity.title,
      body: entity.body,
      hashtags: entity.hashtags,
      createdAt: entity.createdAt,
      likesCount: entity.likesCount,
      isLikedByMe: entity.isLikedByMe,
      status: entity.status,
      replies: entity.replies.map(PostReplyModel.fromEntity).toList(),
    );
  }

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
  final List<PostReplyModel> replies;

  CommunityPost toEntity() => CommunityPost(
        id: id,
        authorId: authorId,
        authorName: authorName,
        isAnonymous: isAnonymous,
        type: type,
        title: title,
        body: body,
        hashtags: hashtags,
        createdAt: createdAt,
        likesCount: likesCount,
        isLikedByMe: isLikedByMe,
        status: status,
        replies: replies.map((r) => r.toEntity()).toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'authorName': authorName,
        'isAnonymous': isAnonymous,
        'type': type.name,
        'title': title,
        'body': body,
        'hashtags': hashtags,
        'createdAt': createdAt.toIso8601String(),
        'likesCount': likesCount,
        'isLikedByMe': isLikedByMe,
        'status': status.name,
        'replies': replies.map((r) => r.toJson()).toList(),
      };
}
