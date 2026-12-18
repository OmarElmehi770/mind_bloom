import 'dart:convert';

import '../../domain/entities/child.dart';

/// Wire format for a child profile stored in Hive and synced with the REST backend.
class ChildModel {
  const ChildModel({
    required this.id,
    required this.parentId,
    required this.name,
    required this.dateOfBirth,
    required this.sex,
    required this.avatarColorIndex,
    required this.createdAt,
    this.photoBase64,
    this.photoUrl,
  });

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final rawFullName = (json['fullName'] as String?)?.trim();
    final rawName = (json['name'] as String?)?.trim();
    final firstName = (json['firstName'] as String?)?.trim() ?? '';
    final lastName = (json['lastName'] as String?)?.trim() ?? '';
    final combined = '$firstName $lastName'.trim();

    final resolvedName = (rawFullName != null && rawFullName.isNotEmpty)
        ? rawFullName
        : (rawName != null && rawName.isNotEmpty)
            ? rawName
            : combined;

    final rawDob = (json['birthDate'] ?? json['dateOfBirth']) as String;
    final rawSex = (json['gender'] ?? json['sex']) as String?;

    return ChildModel(
      id: id,
      parentId: (json['parentId'] as String?) ?? '',
      name: resolvedName,
      dateOfBirth: DateTime.parse(rawDob),
      sex: BiologicalSex.fromApi(rawSex).name,
      photoBase64: json['photoBase64'] as String?,
      photoUrl: json['photoUrl'] as String?,
      avatarColorIndex: (json['avatarColorIndex'] as num?)?.toInt() ?? (id.hashCode.abs() % 6),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now().toUtc(),
    );
  }

  factory ChildModel.fromEntity(Child c) => ChildModel(
        id: c.id,
        parentId: c.parentId,
        name: c.name,
        dateOfBirth: c.dateOfBirth,
        sex: c.sex.name,
        photoBase64: c.photoBytes == null ? null : base64Encode(c.photoBytes!),
        photoUrl: c.photoUrl,
        avatarColorIndex: c.avatarColorIndex,
        createdAt: c.createdAt,
      );

  final String id;
  final String parentId;
  final String name;
  final DateTime dateOfBirth;
  final String sex;
  final String? photoBase64;
  final String? photoUrl;
  final int avatarColorIndex;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'parentId': parentId,
        'name': name,
        'dateOfBirth': _dateOnly(dateOfBirth),
        'sex': sex,
        'photoBase64': photoBase64,
        if (photoUrl != null) 'photoUrl': photoUrl,
        'avatarColorIndex': avatarColorIndex,
        'createdAt': createdAt.toIso8601String(),
      };

  Map<String, dynamic> toApiCreateJson() => {
        'fullName': name,
        'birthDate': _dateOnly(dateOfBirth),
        'gender': BiologicalSex.fromApi(sex).apiValue,
        if (photoUrl != null && photoUrl!.isNotEmpty) 'photoUrl': photoUrl,
      };

  Map<String, dynamic> toApiUpdateJson() => {
        'fullName': name,
        'birthDate': _dateOnly(dateOfBirth),
        'gender': BiologicalSex.fromApi(sex).apiValue,
        if (photoUrl != null) 'photoUrl': photoUrl,
      };

  Child toEntity() => Child(
        id: id,
        parentId: parentId,
        name: name,
        dateOfBirth: dateOfBirth,
        sex: BiologicalSex.fromApi(sex),
        photoBytes: photoBase64 == null ? null : base64Decode(photoBase64!),
        photoUrl: photoUrl,
        avatarColorIndex: avatarColorIndex,
        createdAt: createdAt,
      );

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
