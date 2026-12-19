import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

/// App-wide session state. Drives router navigation and user context.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo) : super(AuthInitial());

  final AuthRepository _repo;

  Future<void> restoreSession() async {
    if (state is AuthLoading) return;
    emit(AuthLoading());
    try {
      final user = await _repo.currentUser();
      if (user != null) {
        emit(AuthSuccess(user: user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthError(message: cleanErrorMessage(e)));
    }
  }

  void setAuthenticated(AppUser user) {
    emit(AuthSuccess(user: user));
  }

  Future<void> logout() async {
    if (state is AuthLoading) return;
    emit(AuthLoading());
    try {
      await _repo.logout();
    } finally {
      emit(AuthUnauthenticated());
    }
  }
}
