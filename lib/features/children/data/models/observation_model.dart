import '../../domain/entities/observation.dart';

class ObservationModel {
  const ObservationModel({
    required this.id,
    required this.childId,
    required this.category,
    required this.note,
    required this.createdAt,
  });

  factory ObservationModel.fromJson(Map<String, dynamic> json) => ObservationModel(
        id: json['id'] as String,
        childId: (json['childId'] as String?) ?? '',
        category: normalizeCategoryFromApi(json['category'] as String?),
        note: (json['content'] as String?) ?? (json['note'] as String?) ?? '',
        createdAt: DateTime.parse(((json['observedAt'] ?? json['createdAt']) as String)),
      );

  factory ObservationModel.fromEntity(Observation obs) => ObservationModel(
        id: obs.id,
        childId: obs.childId,
        category: obs.category,
        note: obs.note,
        createdAt: obs.createdAt,
      );

  final String id;
  final String childId;
  final String category;
  final String note;
  final DateTime createdAt;

  static String normalizeCategoryFromApi(String? raw) {
    final cleaned = raw?.trim() ?? '';
    if (cleaned.isEmpty) return 'General';
    switch (cleaned.toUpperCase()) {
      case 'BEHAVIOR':
      case 'BEHAVIORAL':
        return 'Behavioral';
      case 'SENSORY':
        return 'Sensory';
      case 'LANGUAGE':
      case 'SPEECH':
        return 'Language';
      case 'MOTOR':
      case 'PHYSICAL':
        return 'Motor';
      case 'SLEEP':
        return 'Sleep';
      case 'NUTRITION':
      case 'FEEDING':
        return 'Nutrition';
      case 'SOCIAL':
      case 'EMOTIONAL':
      case 'SOCIAL_EMOTIONAL':
        return 'Social';
      case 'GENERAL':
        return 'General';
      default:
        return cleaned
            .split(RegExp(r'[\s_]+'))
            .where((w) => w.isNotEmpty)
            .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
            .join(' ');
    }
  }

  static String categoryToApi(String category) {
    final cleaned = category.trim();
    if (cleaned.isEmpty) return 'GENERAL';
    if (cleaned.toLowerCase() == 'behavioral') return 'BEHAVIOR';
    return cleaned.toUpperCase().replaceAll(RegExp(r'\s+'), '_');
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'childId': childId,
        'category': category,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  Map<String, dynamic> toApiCreateJson() => {
        'category': categoryToApi(category),
        'content': note.trim(),
        'observedAt': createdAt.toUtc().toIso8601String(),
      };

  Observation toEntity() => Observation(
        id: id,
        childId: childId,
        category: category,
        note: note,
        createdAt: createdAt,
      );
}
