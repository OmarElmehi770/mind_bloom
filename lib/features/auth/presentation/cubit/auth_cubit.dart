import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/auth_usecases.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState._(this.status, [this.user]);

  const AuthState.unknown() : this._(AuthStatus.unknown);
  const AuthState.authenticated(AppUser user) : this._(AuthStatus.authenticated, user);
  const AuthState.unauthenticated() : this._(AuthStatus.unauthenticated);

  final AuthStatus status;
  final AppUser? user;

  @override
  List<Object?> get props => [status, user];
}

/// App-wide session state. Drives router redirects.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._getCurrentUser, this._logoutUser)
      : super(const AuthState.unknown());

  final GetCurrentUser _getCurrentUser;
  final LogoutUser _logoutUser;

  Future<void> restoreSession() async {
    final result = await _getCurrentUser(const NoParams());
    emit(switch (result) {
      Ok(data: final user?) => AuthState.authenticated(user),
      _ => const AuthState.unauthenticated(),
    });
  }

  /// Called after a successful login / registration.
  void authenticated(AppUser user) => emit(AuthState.authenticated(user));

  Future<void> logout() async {
    await _logoutUser(const NoParams());
    emit(const AuthState.unauthenticated());
  }
}
