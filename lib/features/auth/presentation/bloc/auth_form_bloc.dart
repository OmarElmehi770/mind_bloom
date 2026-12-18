import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_form_event.dart';
import 'auth_form_state.dart';

/// Handles login, registration, and password reset submissions.
class AuthFormBloc extends Bloc<AuthFormEvent, AuthFormState> {
  AuthFormBloc(this._repo) : super(const AuthFormState()) {
    on<LoginSubmitted>(_onLoginSubmitted);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<ForgotPasswordSubmitted>(_onForgotPasswordSubmitted);
  }

  final AuthRepository _repo;

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthFormState> emit,
  ) async {
    if (state.status.isSubmitting) return;
    emit(const AuthFormState(status: SubmitStatus.submitting));
    try {
      final user = await _repo.login(email: event.email, password: event.password);
      emit(AuthFormState(status: SubmitStatus.success, user: user));
    } catch (e) {
      emit(AuthFormState(status: SubmitStatus.failure, errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<AuthFormState> emit,
  ) async {
    if (state.status.isSubmitting) return;
    emit(const AuthFormState(status: SubmitStatus.submitting));
    try {
      final user = await _repo.register(
        fullName: event.fullName,
        email: event.email,
        password: event.password,
      );
      emit(AuthFormState(status: SubmitStatus.success, user: user));
    } catch (e) {
      emit(AuthFormState(status: SubmitStatus.failure, errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> _onForgotPasswordSubmitted(
    ForgotPasswordSubmitted event,
    Emitter<AuthFormState> emit,
  ) async {
    if (state.status.isSubmitting) return;
    emit(const AuthFormState(status: SubmitStatus.submitting));
    try {
      await _repo.sendPasswordReset(event.email);
      emit(const AuthFormState(status: SubmitStatus.success));
    } catch (e) {
      emit(AuthFormState(status: SubmitStatus.failure, errorMessage: cleanErrorMessage(e)));
    }
  }
}
