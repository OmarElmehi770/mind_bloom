import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/child.dart';
import '../../domain/usecases/children_usecases.dart';

enum ChildrenStatus { initial, loading, loaded, failure }

class ChildrenState extends Equatable {
  const ChildrenState({
    this.status = ChildrenStatus.initial,
    this.children = const [],
    this.activeChildId,
    this.errorMessage,
  });

  final ChildrenStatus status;
  final List<Child> children;
  final String? activeChildId;
  final String? errorMessage;

  bool get hasChildren => children.isNotEmpty;

  /// The child the whole app is currently focused on (AI context, metrics…).
  Child? get activeChild {
    for (final c in children) {
      if (c.id == activeChildId) return c;
    }
    return children.isEmpty ? null : children.first;
  }

  ChildrenState copyWith({
    ChildrenStatus? status,
    List<Child>? children,
    String? activeChildId,
    String? errorMessage,
  }) =>
      ChildrenState(
        status: status ?? this.status,
        children: children ?? this.children,
        activeChildId: activeChildId ?? this.activeChildId,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, children, activeChildId, errorMessage];
}

/// App-wide list of the parent's children + the active child selection.
class ChildrenCubit extends Cubit<ChildrenState> {
  ChildrenCubit(
    this._getChildren, {
    this.updateChildUseCase,
    this.deleteChildUseCase,
  }) : super(const ChildrenState());

  final GetChildren _getChildren;
  final UpdateChild? updateChildUseCase;
  final DeleteChild? deleteChildUseCase;

  Future<void> load(String parentId) async {
    emit(state.copyWith(status: ChildrenStatus.loading));
    final result = await _getChildren(parentId);
    emit(switch (result) {
      Ok(data: final children) => ChildrenState(
          status: ChildrenStatus.loaded,
          children: children,
          activeChildId: children.any((c) => c.id == state.activeChildId)
              ? state.activeChildId
              : (children.isEmpty ? null : children.first.id),
        ),
      Err(:final failure) =>
        state.copyWith(status: ChildrenStatus.failure, errorMessage: failure.message),
    });
  }

  /// Inserts a newly created child and makes it active.
  void childAdded(Child child) => emit(ChildrenState(
        status: ChildrenStatus.loaded,
        children: [...state.children, child],
        activeChildId: child.id,
      ));

  Future<Result<Child>> updateChild(Child child) async {
    if (updateChildUseCase == null) {
      return Err(const ServerFailure('UpdateChild not provided'));
    }
    final result = await updateChildUseCase!(child);
    if (result is Ok<Child>) {
      final updatedList = state.children.map((c) => c.id == child.id ? result.data : c).toList();
      emit(state.copyWith(children: updatedList));
    }
    return result;
  }

  Future<Result<void>> deleteChild(String childId) async {
    if (deleteChildUseCase == null) {
      return Err(const ServerFailure('DeleteChild not provided'));
    }
    final result = await deleteChildUseCase!(childId);
    if (result is Ok<void>) {
      final updatedList = state.children.where((c) => c.id != childId).toList();
      String? newActiveId = state.activeChildId;
      if (newActiveId == childId) {
        newActiveId = updatedList.isEmpty ? null : updatedList.first.id;
      }
      emit(state.copyWith(children: updatedList, activeChildId: newActiveId));
    }
    return result;
  }

  void selectChild(String childId) {
    if (state.children.any((c) => c.id == childId)) {
      emit(state.copyWith(activeChildId: childId));
    }
  }

  void clear() => emit(const ChildrenState());
}
