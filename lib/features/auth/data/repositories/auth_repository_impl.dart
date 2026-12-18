import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this.remote,
    required this.local,
    required this.storage,
  });

  final AuthRemoteDataSource remote;
  final AuthLocalDataSource local;
  final LocalStorageService storage;

  @override
  Future<AppUser?> currentUser() async {
    final token = await local.readToken();
    if (token == null) return null;
    try {
      final user = await remote.me(token);
      await storage.saveUser(user.toJson());
      return user.toEntity();
    } catch (_) {
      // If AuthInterceptor cleared the token (401), treat session as expired.
      final remainingToken = await local.readToken();
      if (remainingToken == null) {
        await storage.clearUser();
        return null;
      }
      // Offline fallback: return cached user profile from Hive.
      final cached = storage.getUser();
      if (cached != null) {
        return UserModel.fromJson(cached).toEntity();
      }
      return null;
    }
  }

  @override
  Future<AppUser> login({required String email, required String password}) async {
    final res = await remote.login(email.trim().toLowerCase(), password);
    await local.saveToken(res.token);
    await storage.saveUser(res.user.toJson());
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
    await storage.saveUser(res.user.toJson());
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
      await storage.clearUserData();
    }
  }
}
