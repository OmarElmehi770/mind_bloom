import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../entities/child.dart';

/// Input for creating a child profile.
class NewChild extends Equatable {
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

  @override
  List<Object?> get props => [parentId, name, dateOfBirth, sex, photoBytes];
}

abstract interface class ChildrenRepository {
  Future<List<Child>> getChildren(String parentId);
  Future<Child> addChild(NewChild child);
  Future<Child> updateChild(Child child);
  Future<void> deleteChild(String childId);
}
