import 'package:uuid/uuid.dart';

import '../../../../core/utils/validators.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/children_repository.dart';
import '../datasources/children_remote_data_source.dart';
import '../models/child_model.dart';

class ChildrenRepositoryImpl implements ChildrenRepository {
  ChildrenRepositoryImpl(this._remote, {this.uuid = const Uuid()});

  final ChildrenRemoteDataSource _remote;
  final Uuid uuid;

  @override
  Future<List<Child>> getChildren(String parentId) async =>
      (await _remote.fetchChildren(parentId)).map((m) => m.toEntity()).toList();

  @override
  Future<Child> addChild(NewChild input) async {
    final error = Validators.name(input.name, field: 'Child\'s name') ??
        Validators.childDob(input.dateOfBirth) ??
        (input.sex == null ? 'Please select biological sex' : null);
    if (error != null) throw Exception(error);

    final trimmedName = input.name.trim();
    final model = ChildModel.fromEntity(Child(
      id: 'c_${uuid.v4()}',
      parentId: input.parentId,
      name: trimmedName,
      dateOfBirth: input.dateOfBirth!,
      sex: input.sex!,
      photoBytes: input.photoBytes,
      avatarColorIndex: trimmedName.hashCode.abs() % 6,
      createdAt: DateTime.now().toUtc(),
    ));
    return (await _remote.createChild(model)).toEntity();
  }

  @override
  Future<Child> updateChild(Child child) async {
    final error = Validators.name(child.name, field: 'Child\'s name') ??
        Validators.childDob(child.dateOfBirth);
    if (error != null) throw Exception(error);

    return (await _remote.updateChild(ChildModel.fromEntity(child))).toEntity();
  }

  @override
  Future<void> deleteChild(String childId) => _remote.deleteChild(childId);
}
