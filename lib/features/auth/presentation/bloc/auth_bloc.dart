import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// App-wide session state. Drives router navigation and user context.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repo) : super(const AuthState.unknown()) {
    on<AuthRestoreSessionRequested>(_onRestoreSession);
    on<AuthAuthenticated>(_onAuthenticated);
    on<AuthLogoutRequested>(_onLogout);
  }

  final AuthRepository _repo;

  Future<void> _onRestoreSession(
    AuthRestoreSessionRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final user = await _repo.currentUser();
      if (user != null) {
        emit(AuthState.authenticated(user));
      } else {
        emit(const AuthState.unauthenticated());
      }
    } catch (_) {
      emit(const AuthState.unauthenticated());
    }
  }

  void _onAuthenticated(
    AuthAuthenticated event,
    Emitter<AuthState> emit,
  ) {
    emit(AuthState.authenticated(event.user));
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _repo.logout();
    } finally {
      emit(const AuthState.unauthenticated());
    }
  }
}
