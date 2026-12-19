import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/children_repository.dart';
import 'children_state.dart';

class ChildrenCubit extends Cubit<ChildrenState> {
  ChildrenCubit(this._repo) : super(ChildrenInitial());

  final ChildrenRepository _repo;

  Future<void> loadChildren(String parentId) async {
    if (state is ChildrenLoading ||
        (state is ChildrenSuccess && (state as ChildrenSuccess).isSubmitting)) {
      return;
    }
    final previousState = state is ChildrenSuccess
        ? state as ChildrenSuccess
        : null;
    if (previousState == null) {
      emit(ChildrenLoading());
    } else {
      emit(
        ChildrenSuccess(
          children: previousState.children,
          activeChildId: previousState.activeChildId,
          isSubmitting: true,
        ),
      );
    }

    try {
      final children = await _repo.getChildren(parentId);
      final previousActiveId = previousState?.activeChildId;
      final nextActiveId = children.any((c) => c.id == previousActiveId)
          ? previousActiveId
          : (children.isEmpty ? null : children.first.id);
      emit(ChildrenSuccess(children: children, activeChildId: nextActiveId));
    } catch (e) {
      if (previousState != null) {
        emit(
          ChildrenSuccess(
            children: previousState.children,
            activeChildId: previousState.activeChildId,
            errorMessage: cleanErrorMessage(e),
          ),
        );
      } else {
        emit(ChildrenError(message: cleanErrorMessage(e)));
      }
    }
  }

  void addChildToList(Child child) {
    final currentChildren = state is ChildrenSuccess
        ? (state as ChildrenSuccess).children
        : <Child>[];
    emit(
      ChildrenSuccess(
        children: [...currentChildren, child],
        activeChildId: child.id,
      ),
    );
  }

  Future<void> updateChild(Child child) async {
    if (state is! ChildrenSuccess) return;
    final current = state as ChildrenSuccess;
    if (current.isSubmitting) return;

    emit(
      ChildrenSuccess(
        children: current.children,
        activeChildId: current.activeChildId,
        isSubmitting: true,
      ),
    );

    try {
      final updated = await _repo.updateChild(child);
      final updatedList = current.children
          .map((c) => c.id == child.id ? updated : c)
          .toList();
      emit(
        ChildrenSuccess(
          children: updatedList,
          activeChildId: current.activeChildId,
          feedbackMessage: 'Profile updated.',
        ),
      );
    } catch (e) {
      emit(
        ChildrenSuccess(
          children: current.children,
          activeChildId: current.activeChildId,
          errorMessage: cleanErrorMessage(e),
        ),
      );
    }
  }

  Future<void> deleteChild(String childId) async {
    if (state is! ChildrenSuccess) return;
    final current = state as ChildrenSuccess;
    if (current.isSubmitting) return;

    emit(
      ChildrenSuccess(
        children: current.children,
        activeChildId: current.activeChildId,
        isSubmitting: true,
      ),
    );

    try {
      await _repo.deleteChild(childId);
      final updatedList = current.children
          .where((c) => c.id != childId)
          .toList();
      String? newActiveId = current.activeChildId;
      if (newActiveId == childId) {
        newActiveId = updatedList.isEmpty ? null : updatedList.first.id;
      }
      emit(
        ChildrenSuccess(
          children: updatedList,
          activeChildId: newActiveId,
          feedbackMessage: 'Child profile removed.',
        ),
      );
    } catch (e) {
      emit(
        ChildrenSuccess(
          children: current.children,
          activeChildId: current.activeChildId,
          errorMessage: cleanErrorMessage(e),
        ),
      );
    }
  }

  void selectChild(String childId) {
    if (state is! ChildrenSuccess) return;
    final current = state as ChildrenSuccess;
    if (current.children.any((c) => c.id == childId)) {
      emit(ChildrenSuccess(children: current.children, activeChildId: childId));
    }
  }

  void clear() {
    emit(ChildrenInitial());
  }
}
