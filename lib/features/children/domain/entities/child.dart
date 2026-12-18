import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../../core/utils/age_calculator.dart';

enum BiologicalSex {
  female('Girl'),
  male('Boy'),
  other('Other');

  const BiologicalSex(this.label);
  final String label;

  String get displayName => label;

  String get apiValue => switch (this) {
        BiologicalSex.female => 'FEMALE',
        BiologicalSex.male => 'MALE',
        BiologicalSex.other => 'OTHER',
      };

  static BiologicalSex fromApi(String? raw) {
    switch (raw?.trim().toUpperCase()) {
      case 'MALE':
        return BiologicalSex.male;
      case 'FEMALE':
        return BiologicalSex.female;
      case 'OTHER':
        return BiologicalSex.other;
      default:
        return BiologicalSex.other;
    }
  }
}

/// A child profile managed by the parent (FR-04).
class Child extends Equatable {
  const Child({
    required this.id,
    required this.parentId,
    required this.name,
    required this.dateOfBirth,
    required this.sex,
    required this.avatarColorIndex,
    required this.createdAt,
    this.photoBytes,
    this.photoUrl,
  });

  final String id;
  final String parentId;
  final String name;
  final DateTime dateOfBirth;
  final BiologicalSex sex;
  final Uint8List? photoBytes;
  final String? photoUrl;
  final int avatarColorIndex;
  final DateTime createdAt;

  int get ageInMonths => AgeCalculator.ageInMonths(dateOfBirth);
  String get ageLabel => AgeCalculator.describe(dateOfBirth);
  AgeBand get ageBand => AgeCalculator.bandFor(dateOfBirth);
  String get initial =>
      name.trim().isEmpty ? '?' : String.fromCharCode(name.trim().runes.first).toUpperCase();

  Child copyWith({
    String? name,
    DateTime? dateOfBirth,
    BiologicalSex? sex,
    Uint8List? photoBytes,
    String? photoUrl,
    bool clearPhoto = false,
  }) =>
      Child(
        id: id,
        parentId: parentId,
        name: name ?? this.name,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        sex: sex ?? this.sex,
        photoBytes: clearPhoto ? null : (photoBytes ?? this.photoBytes),
        photoUrl: clearPhoto ? null : (photoUrl ?? this.photoUrl),
        avatarColorIndex: avatarColorIndex,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props =>
      [id, parentId, name, dateOfBirth, sex, photoBytes, photoUrl, avatarColorIndex, createdAt];
}
