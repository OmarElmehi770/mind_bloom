import 'package:equatable/equatable.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/entities/app_user.dart';

/// Shared state for login / register / forgot-password forms.
class AuthFormState extends Equatable {
  const AuthFormState({
    this.status = SubmitStatus.idle,
    this.user,
    this.errorMessage,
  });

  final SubmitStatus status;
  final AppUser? user;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, user, errorMessage];
}
