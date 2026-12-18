import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/repositories/children_repository.dart';
import 'add_child_event.dart';
import 'add_child_state.dart';

/// Drives the "Add your child" form.
class AddChildBloc extends Bloc<AddChildEvent, AddChildState> {
  AddChildBloc(this._repo) : super(const AddChildState()) {
    on<AddChildDobChanged>(_onDobChanged);
    on<AddChildSexChanged>(_onSexChanged);
    on<AddChildPhotoChanged>(_onPhotoChanged);
    on<AddChildSubmitted>(_onSubmitted);
  }

  final ChildrenRepository _repo;

  void _onDobChanged(AddChildDobChanged event, Emitter<AddChildState> emit) {
    emit(state.copyWith(dateOfBirth: event.dateOfBirth, status: SubmitStatus.idle));
  }

  void _onSexChanged(AddChildSexChanged event, Emitter<AddChildState> emit) {
    emit(state.copyWith(sex: event.sex, status: SubmitStatus.idle));
  }

  void _onPhotoChanged(AddChildPhotoChanged event, Emitter<AddChildState> emit) {
    emit(event.photoBytes == null
        ? state.copyWith(clearPhoto: true)
        : state.copyWith(photoBytes: event.photoBytes));
  }

  Future<void> _onSubmitted(
    AddChildSubmitted event,
    Emitter<AddChildState> emit,
  ) async {
    if (state.status.isSubmitting) return;
    emit(state.copyWith(status: SubmitStatus.submitting));
    try {
      final child = await _repo.addChild(NewChild(
        parentId: event.parentId,
        name: event.name,
        dateOfBirth: state.dateOfBirth,
        sex: state.sex,
        photoBytes: state.photoBytes,
      ));
      emit(state.copyWith(status: SubmitStatus.success, createdChild: child));
    } catch (e) {
      emit(state.copyWith(
        status: SubmitStatus.failure,
        errorMessage: cleanErrorMessage(e),
      ));
    }
  }
}
