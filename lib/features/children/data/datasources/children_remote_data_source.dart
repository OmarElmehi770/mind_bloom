import '../models/child_model.dart';

/// Remote children API contract.
abstract interface class ChildrenRemoteDataSource {
  Future<List<ChildModel>> fetchChildren(String parentId);
  Future<ChildModel> createChild(ChildModel child);
  Future<ChildModel> updateChild(ChildModel child);
  Future<void> deleteChild(String childId);
}
