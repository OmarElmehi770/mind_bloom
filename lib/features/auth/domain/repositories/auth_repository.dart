import '../entities/app_user.dart';

/// Authentication contract.
abstract interface class AuthRepository {
  /// Restores a persisted session, or returns `null` when signed out.
  Future<AppUser?> currentUser();

  Future<AppUser> login({required String email, required String password});

  /// Registration grants immediate access (no verification wait).
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> logout();
}
