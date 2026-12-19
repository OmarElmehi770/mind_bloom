import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_form_state.dart';

/// Handles login, registration, and password reset submissions.
class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit(this._repo) : super(AuthFormInitial());

  final AuthRepository _repo;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    if (state is AuthFormLoading) return;
    emit(AuthFormLoading());
    try {
      final user = await _repo.login(email: email, password: password);
      emit(AuthFormSuccess(user: user));
    } catch (e) {
      emit(AuthFormError(message: cleanErrorMessage(e)));
    }
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (state is AuthFormLoading) return;
    emit(AuthFormLoading());
    try {
      final user = await _repo.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      emit(AuthFormSuccess(user: user));
    } catch (e) {
      emit(AuthFormError(message: cleanErrorMessage(e)));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    if (state is AuthFormLoading) return;
    emit(AuthFormLoading());
    try {
      await _repo.sendPasswordReset(email);
      emit(AuthFormSuccess());
    } catch (e) {
      emit(AuthFormError(message: cleanErrorMessage(e)));
    }
  }
}
