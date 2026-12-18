import 'package:uuid/uuid.dart';

import '../../../../core/result/result.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/children_repository.dart';
import '../datasources/children_remote_data_source.dart';
import '../models/child_model.dart';

class ChildrenRepositoryImpl implements ChildrenRepository {
  ChildrenRepositoryImpl(this._remote, {this.uuid = const Uuid()});

  final ChildrenRemoteDataSource _remote;
  final Uuid uuid;

  @override
  Future<Result<List<Child>>> getChildren(String parentId) => guard(() async =>
      (await _remote.fetchChildren(parentId)).map((m) => m.toEntity()).toList());

  @override
  Future<Result<Child>> addChild(NewChild input) => guard(() async {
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
      });

  @override
  Future<Result<Child>> updateChild(Child child) => guard(
      () async => (await _remote.updateChild(ChildModel.fromEntity(child))).toEntity());

  @override
  Future<Result<void>> deleteChild(String childId) => guard(() => _remote.deleteChild(childId));
}
