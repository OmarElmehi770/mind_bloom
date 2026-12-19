import '../../domain/entities/child.dart';

abstract class ChildrenState {}

class ChildrenInitial extends ChildrenState {}

class ChildrenLoading extends ChildrenState {}

class ChildrenSuccess extends ChildrenState {
  final List<Child> children;
  final String? activeChildId;
  final bool isSubmitting;
  final String? feedbackMessage;
  final String? errorMessage;

  ChildrenSuccess({
    required this.children,
    this.activeChildId,
    this.isSubmitting = false,
    this.feedbackMessage,
    this.errorMessage,
  });

  bool get hasChildren => children.isNotEmpty;

  /// The child the whole app is currently focused on (AI context, metrics…).
  Child? get activeChild {
    for (final c in children) {
      if (c.id == activeChildId) return c;
    }
    return children.isEmpty ? null : children.first;
  }
}

class ChildrenError extends ChildrenState {
  final String message;
  ChildrenError({required this.message});
}
