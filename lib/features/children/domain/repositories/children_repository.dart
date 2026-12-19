import 'dart:typed_data';

import '../entities/child.dart';

/// Input for creating a child profile.
class NewChild {
  const NewChild({
    required this.parentId,
    required this.name,
    required this.dateOfBirth,
    required this.sex,
    this.photoBytes,
  });

  final String parentId;
  final String name;
  final DateTime? dateOfBirth;
  final BiologicalSex? sex;
  final Uint8List? photoBytes;
}

abstract interface class ChildrenRepository {
  Future<List<Child>> getChildren(String parentId);
  Future<Child> addChild(NewChild child);
  Future<Child> updateChild(Child child);
  Future<void> deleteChild(String childId);
}
