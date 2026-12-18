import '../../../../core/result/result.dart';
import '../entities/app_user.dart';

/// Authentication contract. Implemented by a mock today, REST (Dio) later.
abstract interface class AuthRepository {
  /// Restores a persisted session, or returns `Ok(null)` when signed out.
  Future<Result<AppUser?>> currentUser();

  Future<Result<AppUser>> login({required String email, required String password});

  /// Registration grants immediate access (no verification wait).
  Future<Result<AppUser>> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Result<void>> sendPasswordReset(String email);

  Future<Result<void>> logout();
}
