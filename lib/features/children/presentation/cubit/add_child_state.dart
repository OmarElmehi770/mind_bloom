import '../../domain/entities/child.dart';

abstract class AddChildState {}

class AddChildInitial extends AddChildState {}

class AddChildLoading extends AddChildState {}

class AddChildSuccess extends AddChildState {
  final Child child;
  AddChildSuccess({required this.child});
}

class AddChildError extends AddChildState {
  final String message;
  AddChildError({required this.message});
}
