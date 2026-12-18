import '../../../../core/utils/age_calculator.dart';
import '../../domain/entities/activity_entities.dart';

class ExploreArticleModel {
  const ExploreArticleModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.targetAgeBand,
    required this.readTimeMinutes,
    required this.isVideo,
    required this.body,
    required this.bookmarked,
    this.videoDuration,
  });

  factory ExploreArticleModel.fromJson(Map<String, dynamic> json) => ExploreArticleModel(
        id: json['id'] as String,
        title: json['title'] as String,
        summary: json['summary'] as String,
        category: json['category'] as String,
        targetAgeBand: AgeBand.values.byName(json['targetAgeBand'] as String),
        readTimeMinutes: (json['readTimeMinutes'] as num).toInt(),
        isVideo: json['isVideo'] as bool,
        videoDuration: json['videoDuration'] as String?,
        body: json['body'] as String,
        bookmarked: json['bookmarked'] as bool? ?? false,
      );

  final String id;
  final String title;
  final String summary;
  final String category;
  final AgeBand targetAgeBand;
  final int readTimeMinutes;
  final bool isVideo;
  final String? videoDuration;
  final String body;
  final bool bookmarked;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'summary': summary,
        'category': category,
        'targetAgeBand': targetAgeBand.name,
        'readTimeMinutes': readTimeMinutes,
        'isVideo': isVideo,
        'videoDuration': videoDuration,
        'body': body,
        'bookmarked': bookmarked,
      };

  ExploreArticle toEntity() => ExploreArticle(
        id: id,
        title: title,
        summary: summary,
        category: category,
        targetAgeBand: targetAgeBand,
        readTimeMinutes: readTimeMinutes,
        isVideo: isVideo,
        videoDuration: videoDuration,
        body: body,
        isBookmarked: bookmarked,
      );
}

class ActivityTaskModel {
  const ActivityTaskModel({
    required this.id,
    required this.childId,
    required this.title,
    required this.source,
    required this.assignedBy,
    required this.instructions,
    required this.category,
    required this.dueDate,
    required this.isCompleted,
    this.status = '',
    this.frequency,
    this.durationMinutes,
    this.activityId,
    this.childName,
    this.completedAt,
  });

  factory ActivityTaskModel.fromJson(Map<String, dynamic> json) {
    final nestedActivity = json['activity'] is Map<String, dynamic>
        ? json['activity'] as Map<String, dynamic>
        : null;
    final nestedSpecialist = json['specialist'] is Map<String, dynamic>
        ? json['specialist'] as Map<String, dynamic>
        : null;
    final nestedChild = json['child'] is Map<String, dynamic>
        ? json['child'] as Map<String, dynamic>
        : null;

    final title = (json['title'] as String?) ??
        (nestedActivity?['title'] as String?) ??
        'Assigned Activity';
    final instructions = (json['instructions'] as String?) ??
        (nestedActivity?['instructions'] as String?) ??
        '';

    final rawSource = (json['source'] as String?) ?? 'SPECIALIST';
    final normalizedSource = switch (rawSource.trim().toUpperCase()) {
      'SPECIALIST' => 'Specialist Plan',
      'AI' => 'AI Suggested',
      _ => rawSource,
    };

    final assignedBy = (json['assignedBy'] as String?) ??
        (nestedSpecialist?['fullName'] as String?) ??
        'Specialist';

    final rawCategory = (json['category'] as String?) ??
        (nestedActivity?['category'] as String?) ??
        'GENERAL';
    final normalizedCategory = _normalizeCategory(rawCategory);

    final rawDue = (json['dueDate'] ?? json['assignedAt'] ?? json['createdAt']) as String?;
    final dueDate =
        rawDue != null ? DateTime.parse(rawDue) : DateTime.now().toUtc();

    final rawCompleted = (json['completed'] as bool?) ?? (json['isCompleted'] as bool?);
    final rawStatus = json['status'] as String?;
    final status = rawStatus ?? (rawCompleted == true ? 'COMPLETED' : 'ASSIGNED');
    final isCompleted = rawCompleted ?? (status.trim().toUpperCase() == 'COMPLETED');

    String? resolveChildName() {
      final direct = (json['childName'] as String?)?.trim();
      if (direct != null && direct.isNotEmpty) return direct;
      final full = (nestedChild?['fullName'] as String?)?.trim();
      if (full != null && full.isNotEmpty) return full;
      final first = (nestedChild?['firstName'] as String?)?.trim() ?? '';
      final last = (nestedChild?['lastName'] as String?)?.trim() ?? '';
      final combined = '$first $last'.trim();
      return combined.isEmpty ? null : combined;
    }

    return ActivityTaskModel(
      id: json['id'] as String,
      childId: json['childId'] as String,
      title: title,
      source: normalizedSource,
      assignedBy: assignedBy,
      instructions: instructions,
      category: normalizedCategory,
      dueDate: dueDate,
      isCompleted: isCompleted,
      status: status,
      frequency: json['frequency'] as String?,
      durationMinutes: ((json['durationMinutes'] ??
              nestedActivity?['durationMinutes']) as num?)
          ?.toInt(),
      activityId:
          (json['activityId'] as String?) ?? (nestedActivity?['id'] as String?),
      childName: resolveChildName(),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  static String _normalizeCategory(String raw) {
    final upper = raw.trim().toUpperCase();
    switch (upper) {
      case 'SOCIAL_EMOTIONAL':
        return 'Social-Emotional';
      case 'LANGUAGE':
        return 'Speech & Language';
      case 'MOTOR':
      case 'FINE_MOTOR':
      case 'GROSS_MOTOR':
        return 'Motor Skills';
      case 'SENSORY':
        return 'Sensory & Focus';
      case 'COGNITIVE':
        return 'Cognitive';
      case 'GENERAL':
        return 'General';
      default:
        return raw;
    }
  }

  final String id;
  final String childId;
  final String title;
  final String source;
  final String assignedBy;
  final String instructions;
  final String category;
  final DateTime dueDate;
  final bool isCompleted;
  final String status;
  final String? frequency;
  final int? durationMinutes;
  final String? activityId;
  final String? childName;
  final DateTime? completedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'childId': childId,
        'title': title,
        'source': source,
        'assignedBy': assignedBy,
        'instructions': instructions,
        'category': category,
        'dueDate': dueDate.toIso8601String(),
        'isCompleted': isCompleted,
        if (status.isNotEmpty) 'status': status,
        'frequency': ?frequency,
        'durationMinutes': ?durationMinutes,
        'activityId': ?activityId,
        'childName': ?childName,
        if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
      };

  ActivityTask toEntity() => ActivityTask(
        id: id,
        childId: childId,
        title: title,
        source: source,
        assignedBy: assignedBy,
        instructions: instructions,
        category: category,
        dueDate: dueDate,
        isCompleted: isCompleted,
        status: status,
        frequency: frequency,
        durationMinutes: durationMinutes,
        activityId: activityId,
        childName: childName,
        completedAt: completedAt,
      );
}
