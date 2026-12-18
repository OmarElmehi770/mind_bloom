import 'package:equatable/equatable.dart';

import '../../../../core/utils/age_calculator.dart';

/// Tier 1: Explore Articles & Video Guides
class ExploreArticle extends Equatable {
  const ExploreArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.targetAgeBand,
    required this.readTimeMinutes,
    required this.isVideo,
    required this.body,
    required this.isBookmarked,
    this.videoDuration,
  });

  final String id;
  final String title;
  final String summary;
  final String category;
  final AgeBand targetAgeBand;
  final int readTimeMinutes;
  final bool isVideo;
  final String? videoDuration;
  final String body;
  final bool isBookmarked;

  String get content => body;
  String get author => 'MindBloom Clinical Team';

  ExploreArticle copyWith({bool? isBookmarked}) => ExploreArticle(
        id: id,
        title: title,
        summary: summary,
        category: category,
        targetAgeBand: targetAgeBand,
        readTimeMinutes: readTimeMinutes,
        isVideo: isVideo,
        videoDuration: videoDuration,
        body: body,
        isBookmarked: isBookmarked ?? this.isBookmarked,
      );

  @override
  List<Object?> get props => [
        id,
        title,
        summary,
        category,
        targetAgeBand,
        readTimeMinutes,
        isVideo,
        videoDuration,
        body,
        isBookmarked,
      ];
}

/// Tier 3: Personalized Activity Task
class ActivityTask extends Equatable {
  const ActivityTask({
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

  final String id;
  final String childId;
  final String title;
  final String source; // 'AI Suggested' | 'Specialist Plan'
  final String assignedBy;
  final String instructions;
  final String category;
  final DateTime dueDate;
  final bool isCompleted;
  final String status; // 'ASSIGNED' | 'IN_PROGRESS' | 'COMPLETED' | 'RETRACTED'
  final String? frequency;
  final int? durationMinutes;
  final String? activityId;
  final String? childName;
  final DateTime? completedAt;

  String get description => instructions;
  String get effectiveStatus =>
      status.isNotEmpty ? status : (isCompleted ? 'COMPLETED' : 'ASSIGNED');
  bool get isRetracted => effectiveStatus.toUpperCase() == 'RETRACTED';
  bool get isInProgress => effectiveStatus.toUpperCase() == 'IN_PROGRESS';
  bool get isAiSuggested => source.toLowerCase().contains('ai');

  bool get isOverdue => !isCompleted && !isRetracted && dueDate.isBefore(DateTime.now());

  ActivityTask copyWith({
    bool? isCompleted,
    String? status,
    DateTime? completedAt,
  }) =>
      ActivityTask(
        id: id,
        childId: childId,
        title: title,
        source: source,
        assignedBy: assignedBy,
        instructions: instructions,
        category: category,
        dueDate: dueDate,
        isCompleted: isCompleted ?? this.isCompleted,
        status: status ?? this.status,
        frequency: frequency,
        durationMinutes: durationMinutes,
        activityId: activityId,
        childName: childName,
        completedAt: completedAt ?? this.completedAt,
      );

  @override
  List<Object?> get props => [
        id,
        childId,
        title,
        source,
        assignedBy,
        instructions,
        category,
        dueDate,
        isCompleted,
        status,
        frequency,
        durationMinutes,
        activityId,
        childName,
        completedAt,
      ];
}
