import 'package:equatable/equatable.dart';

import '../../domain/entities/child.dart';

sealed class ChildrenEvent extends Equatable {
  const ChildrenEvent();

  @override
  List<Object?> get props => [];
}

final class ChildrenLoadRequested extends ChildrenEvent {
  const ChildrenLoadRequested(this.parentId);

  final String parentId;

  @override
  List<Object?> get props => [parentId];
}

final class ChildAdded extends ChildrenEvent {
  const ChildAdded(this.child);

  final Child child;

  @override
  List<Object?> get props => [child];
}

final class ChildUpdated extends ChildrenEvent {
  const ChildUpdated(this.child);

  final Child child;

  @override
  List<Object?> get props => [child];
}

final class ChildDeleted extends ChildrenEvent {
  const ChildDeleted(this.childId);

  final String childId;

  @override
  List<Object?> get props => [childId];
}

final class ChildSelected extends ChildrenEvent {
  const ChildSelected(this.childId);

  final String childId;

  @override
  List<Object?> get props => [childId];
}

final class ChildrenCleared extends ChildrenEvent {
  const ChildrenCleared();
}
