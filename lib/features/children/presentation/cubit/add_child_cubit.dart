import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/children_repository.dart';
import 'add_child_state.dart';

/// Drives the "Add your child" form.
class AddChildCubit extends Cubit<AddChildState> {
  AddChildCubit(this._repo) : super(AddChildInitial());

  final ChildrenRepository _repo;

  DateTime? dateOfBirth;
  BiologicalSex? sex;
  Uint8List? photoBytes;

  void setDateOfBirth(DateTime value) {
    dateOfBirth = value;
    emit(AddChildInitial());
  }

  void setSex(BiologicalSex value) {
    sex = value;
    emit(AddChildInitial());
  }

  void setPhoto(Uint8List? bytes) {
    photoBytes = bytes;
    emit(AddChildInitial());
  }

  Future<void> submit({
    required String parentId,
    required String name,
  }) async {
    if (state is AddChildLoading) return;
    emit(AddChildLoading());
    try {
      final child = await _repo.addChild(NewChild(
        parentId: parentId,
        name: name,
        dateOfBirth: dateOfBirth,
        sex: sex,
        photoBytes: photoBytes,
      ));
      emit(AddChildSuccess(child: child));
    } catch (e) {
      emit(AddChildError(message: cleanErrorMessage(e)));
    }
  }
}
