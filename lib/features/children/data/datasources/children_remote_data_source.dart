import '../../../../core/error/exceptions.dart';
import '../../../../core/mock/mock_database.dart';
import '../../../../core/mock/mock_latency.dart';
import '../models/child_model.dart';

/// Remote children API contract (to be backed by Dio later).
abstract interface class ChildrenRemoteDataSource {
  Future<List<ChildModel>> fetchChildren(String parentId);
  Future<ChildModel> createChild(ChildModel child);
  Future<ChildModel> updateChild(ChildModel child);
  Future<void> deleteChild(String childId);
}

class MockChildrenRemoteDataSource implements ChildrenRemoteDataSource {
  MockChildrenRemoteDataSource(this._db, this._latency);

  final MockDatabase _db;
  final MockLatency _latency;
  static const _table = 'children';

  @override
  Future<List<ChildModel>> fetchChildren(String parentId) async {
    await _latency();
    final rows = _db.where(_table, (r) => r['parentId'] == parentId)
      ..sort((a, b) => (a['createdAt'] as String).compareTo(b['createdAt'] as String));
    return rows.map(ChildModel.fromJson).toList();
  }

  @override
  Future<ChildModel> createChild(ChildModel child) async {
    await _latency();
    return ChildModel.fromJson(await _db.insert(_table, child.toJson()));
  }

  @override
  Future<ChildModel> updateChild(ChildModel child) async {
    await _latency();
    final row = await _db.update(_table, child.toJson());
    if (row == null) throw const NotFoundException('This child profile no longer exists.');
    return ChildModel.fromJson(row);
  }

  @override
  Future<void> deleteChild(String childId) async {
    await _latency();
    if (!await _db.delete(_table, childId)) {
      throw const NotFoundException('This child profile no longer exists.');
    }
  }
}
