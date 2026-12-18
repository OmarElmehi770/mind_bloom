import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/repositories/children_repository.dart';
import 'children_event.dart';
import 'children_state.dart';

/// App-wide list of the parent's children + the active child selection.
class ChildrenBloc extends Bloc<ChildrenEvent, ChildrenState> {
  ChildrenBloc(this._repo) : super(const ChildrenState()) {
    on<ChildrenLoadRequested>(_onLoadRequested);
    on<ChildAdded>(_onChildAdded);
    on<ChildUpdated>(_onChildUpdated);
    on<ChildDeleted>(_onChildDeleted);
    on<ChildSelected>(_onChildSelected);
    on<ChildrenCleared>(_onCleared);
  }

  final ChildrenRepository _repo;

  Future<void> _onLoadRequested(
    ChildrenLoadRequested event,
    Emitter<ChildrenState> emit,
  ) async {
    emit(state.copyWith(status: ChildrenStatus.loading));
    try {
      final children = await _repo.getChildren(event.parentId);
      emit(ChildrenState(
        status: ChildrenStatus.loaded,
        children: children,
        activeChildId: children.any((c) => c.id == state.activeChildId)
            ? state.activeChildId
            : (children.isEmpty ? null : children.first.id),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ChildrenStatus.failure,
        errorMessage: cleanErrorMessage(e),
      ));
    }
  }

  void _onChildAdded(ChildAdded event, Emitter<ChildrenState> emit) {
    emit(ChildrenState(
      status: ChildrenStatus.loaded,
      children: [...state.children, event.child],
      activeChildId: event.child.id,
    ));
  }

  Future<void> _onChildUpdated(
    ChildUpdated event,
    Emitter<ChildrenState> emit,
  ) async {
    try {
      final updated = await _repo.updateChild(event.child);
      final updatedList =
          state.children.map((c) => c.id == event.child.id ? updated : c).toList();
      emit(state.copyWith(
        children: updatedList,
        feedbackMessage: 'Profile updated.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> _onChildDeleted(
    ChildDeleted event,
    Emitter<ChildrenState> emit,
  ) async {
    try {
      await _repo.deleteChild(event.childId);
      final updatedList =
          state.children.where((c) => c.id != event.childId).toList();
      String? newActiveId = state.activeChildId;
      if (newActiveId == event.childId) {
        newActiveId = updatedList.isEmpty ? null : updatedList.first.id;
      }
      emit(state.copyWith(
        children: updatedList,
        activeChildId: newActiveId,
        clearActiveChild: newActiveId == null,
        feedbackMessage: 'Child profile removed.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
    }
  }

  void _onChildSelected(ChildSelected event, Emitter<ChildrenState> emit) {
    if (state.children.any((c) => c.id == event.childId)) {
      emit(state.copyWith(activeChildId: event.childId));
    }
  }

  void _onCleared(ChildrenCleared event, Emitter<ChildrenState> emit) {
    emit(const ChildrenState());
  }
}
