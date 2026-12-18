import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final AuthRemoteDataSource remote;
  final AuthLocalDataSource local;

  @override
  Future<AppUser?> currentUser() async {
    final token = await local.readToken();
    if (token == null) return null;
    try {
      return (await remote.me(token)).toEntity();
    } catch (_) {
      await local.clear();
      return null;
    }
  }

  @override
  Future<AppUser> login({required String email, required String password}) async {
    final res = await remote.login(email.trim().toLowerCase(), password);
    await local.saveToken(res.token);
    return res.user.toEntity();
  }

  @override
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final res = await remote.register(
      fullName.trim(),
      email.trim().toLowerCase(),
      password,
    );
    await local.saveToken(res.token);
    return res.user.toEntity();
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      remote.sendPasswordReset(email.trim().toLowerCase());

  @override
  Future<void> logout() async {
    final token = await local.readToken();
    try {
      if (token != null) {
        await remote.logout(token);
      }
    } catch (_) {
      // Still sign out locally if the server is unreachable.
    } finally {
      await local.clear();
    }
  }
}
