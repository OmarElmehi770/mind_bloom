import '../../../../core/error/exceptions.dart';
import '../../../../core/result/result.dart';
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
  Future<Result<AppUser?>> currentUser() => guard(() async {
        final token = await local.readToken();
        if (token == null) return null;
        try {
          return (await remote.me(token)).toEntity();
        } on AuthException {
          await local.clear();
          return null;
        }
      });

  @override
  Future<Result<AppUser>> login({required String email, required String password}) =>
      guard(() async {
        final res = await remote.login(email, password);
        await local.saveToken(res.token);
        return res.user.toEntity();
      });

  @override
  Future<Result<AppUser>> register({
    required String fullName,
    required String email,
    required String password,
  }) =>
      guard(() async {
        final res = await remote.register(fullName, email, password);
        await local.saveToken(res.token);
        return res.user.toEntity();
      });

  @override
  Future<Result<void>> sendPasswordReset(String email) =>
      guard(() => remote.sendPasswordReset(email));

  @override
  Future<Result<void>> logout() => guard(() async {
        final token = await local.readToken();
        if (token != null) {
          try {
            await remote.logout(token);
          } on ServerException {
            // Still sign out locally if the server is unreachable.
          }
        }
        await local.clear();
      });
}
