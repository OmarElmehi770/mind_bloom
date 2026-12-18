import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/presentation/submit_status.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/children_repository.dart';
import '../../domain/usecases/children_usecases.dart';

class AddChildState extends Equatable {
  const AddChildState({
    this.dateOfBirth,
    this.sex,
    this.photoBytes,
    this.status = SubmitStatus.idle,
    this.createdChild,
    this.errorMessage,
  });

  final DateTime? dateOfBirth;
  final BiologicalSex? sex;
  final Uint8List? photoBytes;
  final SubmitStatus status;
  final Child? createdChild;
  final String? errorMessage;

  AddChildState copyWith({
    DateTime? dateOfBirth,
    BiologicalSex? sex,
    Uint8List? photoBytes,
    bool clearPhoto = false,
    SubmitStatus? status,
    Child? createdChild,
    String? errorMessage,
  }) =>
      AddChildState(
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        sex: sex ?? this.sex,
        photoBytes: clearPhoto ? null : (photoBytes ?? this.photoBytes),
        status: status ?? this.status,
        createdChild: createdChild ?? this.createdChild,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [dateOfBirth, sex, photoBytes, status, createdChild, errorMessage];
}

/// Drives the "Add your child" form. Form field values the user picks via
/// pickers (DOB, sex, photo) live in state so they survive rebuilds/errors.
class AddChildCubit extends Cubit<AddChildState> {
  AddChildCubit(this._addChild) : super(const AddChildState());

  final AddChild _addChild;

  void dobChanged(DateTime dob) => emit(state.copyWith(dateOfBirth: dob, status: SubmitStatus.idle));
  void sexChanged(BiologicalSex sex) => emit(state.copyWith(sex: sex, status: SubmitStatus.idle));
  void photoChanged(Uint8List? bytes) => emit(bytes == null
      ? state.copyWith(clearPhoto: true)
      : state.copyWith(photoBytes: bytes));

  Future<void> submit({required String parentId, required String name}) async {
    if (state.status.isSubmitting) return;
    emit(state.copyWith(status: SubmitStatus.submitting));
    final result = await _addChild(NewChild(
      parentId: parentId,
      name: name,
      dateOfBirth: state.dateOfBirth,
      sex: state.sex,
      photoBytes: state.photoBytes,
    ));
    emit(result.fold(
      (f) => state.copyWith(status: SubmitStatus.failure, errorMessage: f.message),
      (child) => state.copyWith(status: SubmitStatus.success, createdChild: child),
    ));
  }
}
