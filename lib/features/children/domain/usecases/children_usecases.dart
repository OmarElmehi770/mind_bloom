import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/validators.dart';
import '../entities/child.dart';
import '../repositories/children_repository.dart';

class GetChildren implements UseCase<List<Child>, String> {
  const GetChildren(this._repo);
  final ChildrenRepository _repo;

  @override
  Future<Result<List<Child>>> call(String parentId) => _repo.getChildren(parentId);
}

/// Validates business rules (0–8 years scope, required fields) before saving.
class AddChild implements UseCase<Child, NewChild> {
  const AddChild(this._repo);
  final ChildrenRepository _repo;

  @override
  Future<Result<Child>> call(NewChild input) async {
    final error = Validators.name(input.name, field: 'Child\'s name') ??
        Validators.childDob(input.dateOfBirth) ??
        (input.sex == null ? 'Please select biological sex' : null);
    if (error != null) return Err(ValidationFailure(error));
    return _repo.addChild(input);
  }
}

class UpdateChild implements UseCase<Child, Child> {
  const UpdateChild(this._repo);
  final ChildrenRepository _repo;

  @override
  Future<Result<Child>> call(Child child) async {
    final error = Validators.name(child.name, field: 'Child\'s name') ??
        Validators.childDob(child.dateOfBirth);
    if (error != null) return Err(ValidationFailure(error));
    return _repo.updateChild(child);
  }
}

class DeleteChild implements UseCase<void, String> {
  const DeleteChild(this._repo);
  final ChildrenRepository _repo;

  @override
  Future<Result<void>> call(String childId) => _repo.deleteChild(childId);
}

