import '../../domain/entities/app_user.dart';

abstract class AuthFormState {}

class AuthFormInitial extends AuthFormState {}

class AuthFormLoading extends AuthFormState {}

class AuthFormSuccess extends AuthFormState {
  final AppUser? user;
  AuthFormSuccess({this.user});
}

class AuthFormError extends AuthFormState {
  final String message;
  AuthFormError({required this.message});
}
