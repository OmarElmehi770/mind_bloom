import 'package:uuid/uuid.dart';

import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/utils/app_types.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/children_repository.dart';
import '../datasources/children_remote_data_source.dart';
import '../models/child_model.dart';

class ChildrenRepositoryImpl implements ChildrenRepository {
  ChildrenRepositoryImpl(
    this._remote,
    this._storage, {
    this.uuid = const Uuid(),
  });

  final ChildrenRemoteDataSource _remote;
  final LocalStorageService _storage;
  final Uuid uuid;

  @override
  Future<List<Child>> getChildren(String parentId) async {
    try {
      final models = await _remote.fetchChildren(parentId);
      await _storage.saveChildren(
        parentId,
        models.map((m) => m.toJson()).toList(),
      );
      return models.map((m) => m.toEntity()).toList();
    } catch (_) {
      final cached = _storage.getChildren(parentId);
      if (cached != null) {
        return cached
            .map(ChildModel.fromJson)
            .map((m) => m.toEntity())
            .toList();
      }
      rethrow;
    }
  }

  @override
  Future<Child> addChild(NewChild input) async {
    final error =
        Validators.name(input.name, field: 'Child\'s name') ??
        Validators.childDob(input.dateOfBirth) ??
        (input.sex == null ? 'Please select biological sex' : null);
    if (error != null) throw Exception(error);

    final trimmedName = input.name.trim();
    final localModel = ChildModel.fromEntity(
      Child(
        id: 'c_${uuid.v4()}',
        parentId: input.parentId,
        name: trimmedName,
        dateOfBirth: input.dateOfBirth!,
        sex: input.sex!,
        photoBytes: input.photoBytes,
        avatarColorIndex: trimmedName.hashCode.abs() % 6,
        createdAt: DateTime.now().toUtc(),
      ),
    );

    late ChildModel saved;
    try {
      saved = await _remote.createChild(localModel);
    } catch (e) {
      if (!isNetworkError(e)) rethrow;
      saved = localModel;
    }

    final existing =
        _storage.getChildren(input.parentId) ?? <Map<String, dynamic>>[];
    existing.add(saved.toJson());
    await _storage.saveChildren(input.parentId, existing);

    return saved.toEntity();
  }

  @override
  Future<Child> updateChild(Child child) async {
    final error =
        Validators.name(child.name, field: 'Child\'s name') ??
        Validators.childDob(child.dateOfBirth);
    if (error != null) throw Exception(error);

    final localModel = ChildModel.fromEntity(child);
    late ChildModel saved;
    try {
      saved = await _remote.updateChild(localModel);
    } catch (e) {
      if (!isNetworkError(e)) rethrow;
      saved = localModel;
    }

    final existing =
        _storage.getChildren(child.parentId) ?? <Map<String, dynamic>>[];
    final index = existing.indexWhere((c) => c['id'] == child.id);
    if (index >= 0) {
      existing[index] = saved.toJson();
    } else {
      existing.add(saved.toJson());
    }
    await _storage.saveChildren(child.parentId, existing);

    return saved.toEntity();
  }

  @override
  Future<void> deleteChild(String childId) async {
    try {
      await _remote.deleteChild(childId);
    } catch (e) {
      if (!isNetworkError(e)) rethrow;
    }
    await _storage.removeChildFromAllCaches(childId);
  }
}
