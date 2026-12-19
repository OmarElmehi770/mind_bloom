import '../../../../core/utils/age_calculator.dart';
import '../../domain/entities/milestone.dart';

class MilestoneModel {
  const MilestoneModel({
    required this.id,
    required this.ageBand,
    required this.domain,
    required this.title,
    required this.description,
    required this.completedChildIds,
    this.childMilestoneId,
    this.completedAt,
    this.notes,
    this.minAgeMonths,
    this.maxAgeMonths,
    this.achieved,
  });

  factory MilestoneModel.fromJson(
    Map<String, dynamic> json, {
    String? childId,
  }) {
    final nestedCatalog = json['milestone'] is Map<String, dynamic>
        ? json['milestone'] as Map<String, dynamic>
        : null;

    final id =
        (json['milestoneId'] as String?) ??
        (nestedCatalog?['id'] as String?) ??
        (json['id'] as String);
    final childMilestoneId =
        (json['childMilestoneId'] as String?) ??
        (json['milestoneId'] != null ? json['id'] as String? : null);

    final title =
        (json['title'] as String?) ??
        (nestedCatalog?['title'] as String?) ??
        '';
    final description =
        (json['description'] as String?) ??
        (nestedCatalog?['description'] as String?) ??
        '';

    final minAge =
        ((json['minAgeMonths'] ?? nestedCatalog?['minAgeMonths']) as num?)
            ?.toInt();
    final maxAge =
        ((json['maxAgeMonths'] ?? nestedCatalog?['maxAgeMonths']) as num?)
            ?.toInt();
    final rawAgeBand =
        (json['ageBand'] ?? nestedCatalog?['ageBand']) as String?;

    final ageBand = rawAgeBand != null
        ? AgeBand.values.byName(rawAgeBand)
        : AgeBand.fromMonths(
            ((minAge ?? maxAge ?? 24) + (maxAge ?? minAge ?? 24)) ~/ 2,
          );

    final domain = MilestoneDomain.fromApi(
      (json['domain'] ?? nestedCatalog?['domain']) as String?,
    );

    final achieved = json['achieved'] as bool?;
    final achievedAtRaw =
        (json['achievedAt'] ?? json['completedAt']) as String?;
    final completedAt = achievedAtRaw != null
        ? DateTime.parse(achievedAtRaw)
        : null;
    final notes = json['notes'] as String?;

    final completedChildIds =
        (json['completedChildIds'] as List<dynamic>?)
            ?.cast<String>()
            .toList() ??
        <String>[];
    if (achieved == true &&
        childId != null &&
        !completedChildIds.contains(childId)) {
      completedChildIds.add(childId);
    }

    return MilestoneModel(
      id: id,
      ageBand: ageBand,
      domain: domain,
      title: title,
      description: description,
      completedChildIds: completedChildIds,
      childMilestoneId: childMilestoneId,
      completedAt: completedAt,
      notes: notes,
      minAgeMonths: minAge,
      maxAgeMonths: maxAge,
      achieved: achieved,
    );
  }

  final String id;
  final AgeBand ageBand;
  final MilestoneDomain domain;
  final String title;
  final String description;
  final List<String> completedChildIds;
  final String? childMilestoneId;
  final DateTime? completedAt;
  final String? notes;
  final int? minAgeMonths;
  final int? maxAgeMonths;
  final bool? achieved;

  Map<String, dynamic> toJson() => {
    'id': id,
    'ageBand': ageBand.name,
    'domain': domain.name,
    'title': title,
    'description': description,
    'completedChildIds': completedChildIds,
    if (childMilestoneId != null) 'childMilestoneId': childMilestoneId,
    if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
    if (notes != null) 'notes': notes,
    if (minAgeMonths != null) 'minAgeMonths': minAgeMonths,
    if (maxAgeMonths != null) 'maxAgeMonths': maxAgeMonths,
    if (achieved != null) 'achieved': achieved,
  };

  Milestone toEntity(String childId) => Milestone(
    id: id,
    ageBand: ageBand,
    domain: domain,
    title: title,
    description: description,
    isCompleted: achieved ?? completedChildIds.contains(childId),
    completedAt: completedAt,
    childMilestoneId: childMilestoneId,
    notes: notes,
    minAgeMonths: minAgeMonths,
    maxAgeMonths: maxAgeMonths,
  );
}
