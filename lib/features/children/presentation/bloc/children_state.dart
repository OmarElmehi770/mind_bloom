import 'package:equatable/equatable.dart';

import '../../domain/entities/child.dart';

enum ChildrenStatus { initial, loading, loaded, failure }

class ChildrenState extends Equatable {
  const ChildrenState({
    this.status = ChildrenStatus.initial,
    this.children = const [],
    this.activeChildId,
    this.errorMessage,
    this.feedbackMessage,
  });

  final ChildrenStatus status;
  final List<Child> children;
  final String? activeChildId;
  final String? errorMessage;
  final String? feedbackMessage;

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
    bool clearActiveChild = false,
    String? errorMessage,
    String? feedbackMessage,
  }) =>
      ChildrenState(
        status: status ?? this.status,
        children: children ?? this.children,
        activeChildId: clearActiveChild ? null : (activeChildId ?? this.activeChildId),
        errorMessage: errorMessage,
        feedbackMessage: feedbackMessage,
      );

  @override
  List<Object?> get props => [status, children, activeChildId, errorMessage, feedbackMessage];
}
