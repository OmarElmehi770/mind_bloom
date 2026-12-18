import 'package:equatable/equatable.dart';

import '../../../../core/utils/age_calculator.dart';

enum MilestoneDomain {
  physical('Physical & Motor'),
  cognitive('Cognitive'),
  speech('Speech & Language'),
  social('Social-Emotional');

  const MilestoneDomain(this.label);
  final String label;

  String get displayName => label;
  static const socialEmotional = social;

  static MilestoneDomain fromApi(String? raw) {
    switch (raw?.trim().toUpperCase()) {
      case 'PHYSICAL':
      case 'MOTOR':
      case 'SELF_CARE':
        return MilestoneDomain.physical;
      case 'COGNITIVE':
        return MilestoneDomain.cognitive;
      case 'SPEECH':
      case 'LANGUAGE':
        return MilestoneDomain.speech;
      case 'SOCIAL':
      case 'EMOTIONAL':
      case 'SOCIAL_EMOTIONAL':
      case 'SOCIALEMOTIONAL':
        return MilestoneDomain.social;
      default:
        return MilestoneDomain.cognitive;
    }
  }
}

class Milestone extends Equatable {
  const Milestone({
    required this.id,
    required this.ageBand,
    required this.domain,
    required this.title,
    required this.description,
    required this.isCompleted,
    this.completedAt,
    this.childMilestoneId,
    this.notes,
    this.minAgeMonths,
    this.maxAgeMonths,
  });

  final String id;
  final AgeBand ageBand;
  final MilestoneDomain domain;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? childMilestoneId;
  final String? notes;
  final int? minAgeMonths;
  final int? maxAgeMonths;

  String get ageRangeLabel {
    if (minAgeMonths != null && maxAgeMonths != null) {
      return '$minAgeMonths–$maxAgeMonths mos';
    }
    return ageBand.label;
  }

  Milestone copyWith({
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    String? childMilestoneId,
    String? notes,
    int? minAgeMonths,
    int? maxAgeMonths,
  }) =>
      Milestone(
        id: id,
        ageBand: ageBand,
        domain: domain,
        title: title,
        description: description,
        isCompleted: isCompleted ?? this.isCompleted,
        completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
        childMilestoneId: childMilestoneId ?? this.childMilestoneId,
        notes: notes ?? this.notes,
        minAgeMonths: minAgeMonths ?? this.minAgeMonths,
        maxAgeMonths: maxAgeMonths ?? this.maxAgeMonths,
      );

  @override
  List<Object?> get props => [
        id,
        ageBand,
        domain,
        title,
        description,
        isCompleted,
        completedAt,
        childMilestoneId,
        notes,
        minAgeMonths,
        maxAgeMonths,
      ];
}
