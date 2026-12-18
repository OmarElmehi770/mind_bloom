import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/presentation/submit_status.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/auth_usecases.dart';

/// Shared state for login / register / forgot-password forms.
class AuthFormState extends Equatable {
  const AuthFormState({this.status = SubmitStatus.idle, this.user, this.errorMessage});

  final SubmitStatus status;
  final AppUser? user;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, user, errorMessage];
}

class LoginCubit extends Cubit<AuthFormState> {
  LoginCubit(this._login) : super(const AuthFormState());
  final LoginUser _login;

  Future<void> submit({required String email, required String password}) async {
    if (state.status.isSubmitting) return;
    emit(const AuthFormState(status: SubmitStatus.submitting));
    final result = await _login(LoginParams(email: email, password: password));
    emit(result.fold(
      (f) => AuthFormState(status: SubmitStatus.failure, errorMessage: f.message),
      (user) => AuthFormState(status: SubmitStatus.success, user: user),
    ));
  }
}

class RegisterCubit extends Cubit<AuthFormState> {
  RegisterCubit(this._register) : super(const AuthFormState());
  final RegisterUser _register;

  Future<void> submit({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (state.status.isSubmitting) return;
    emit(const AuthFormState(status: SubmitStatus.submitting));
    final result = await _register(
      RegisterParams(fullName: fullName, email: email, password: password),
    );
    emit(result.fold(
      (f) => AuthFormState(status: SubmitStatus.failure, errorMessage: f.message),
      (user) => AuthFormState(status: SubmitStatus.success, user: user),
    ));
  }
}

class ForgotPasswordCubit extends Cubit<AuthFormState> {
  ForgotPasswordCubit(this._send) : super(const AuthFormState());
  final SendPasswordReset _send;

  Future<void> submit(String email) async {
    if (state.status.isSubmitting) return;
    emit(const AuthFormState(status: SubmitStatus.submitting));
    final result = await _send(email);
    emit(switch (result) {
      Ok() => const AuthFormState(status: SubmitStatus.success),
      Err(:final failure) =>
        AuthFormState(status: SubmitStatus.failure, errorMessage: failure.message),
    });
  }
}
