import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUser implements UseCase<AppUser?, NoParams> {
  const GetCurrentUser(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<AppUser?>> call(NoParams params) => _repo.currentUser();
}

class LoginParams extends Equatable {
  const LoginParams({required this.email, required this.password});
  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class LoginUser implements UseCase<AppUser, LoginParams> {
  const LoginUser(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<AppUser>> call(LoginParams p) =>
      _repo.login(email: p.email.trim().toLowerCase(), password: p.password);
}

class RegisterParams extends Equatable {
  const RegisterParams({required this.fullName, required this.email, required this.password});
  final String fullName;
  final String email;
  final String password;

  @override
  List<Object?> get props => [fullName, email, password];
}

class RegisterUser implements UseCase<AppUser, RegisterParams> {
  const RegisterUser(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<AppUser>> call(RegisterParams p) => _repo.register(
        fullName: p.fullName.trim(),
        email: p.email.trim().toLowerCase(),
        password: p.password,
      );
}

class SendPasswordReset implements UseCase<void, String> {
  const SendPasswordReset(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<void>> call(String email) => _repo.sendPasswordReset(email.trim().toLowerCase());
}

class LogoutUser implements UseCase<void, NoParams> {
  const LogoutUser(this._repo);
  final AuthRepository _repo;

  @override
  Future<Result<void>> call(NoParams params) => _repo.logout();
}
