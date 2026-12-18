import '../models/user_model.dart';

/// Remote auth API contract.
abstract interface class AuthRemoteDataSource {
  Future<AuthResponseModel> login(String email, String password);
  Future<AuthResponseModel> register(String fullName, String email, String password);
  Future<UserModel> me(String token);
  Future<void> sendPasswordReset(String email);
  Future<void> logout(String token);
}
