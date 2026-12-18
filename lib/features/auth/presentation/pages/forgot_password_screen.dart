import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_types.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../bloc/auth_form_bloc.dart';
import '../bloc/auth_form_event.dart';
import '../bloc/auth_form_state.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthFormBloc>(),
      child: const _ForgotPasswordForm(),
    );
  }
}

class _ForgotPasswordForm extends StatefulWidget {
  const _ForgotPasswordForm();

  @override
  State<_ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<_ForgotPasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthFormBloc>().add(ForgotPasswordSubmitted(_emailController.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocBuilder<AuthFormBloc, AuthFormState>(
        builder: (context, state) {
          final isSuccess = state.status == SubmitStatus.success;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: isSuccess
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: AppSpacing.xxl),
                        Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            color: AppColors.successContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.mark_email_read_rounded,
                            color: AppColors.success,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text('Reset Link Sent', style: AppTypography.h1, textAlign: TextAlign.center),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'If an account exists for ${_emailController.text}, you will receive password reset instructions shortly.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        MbButton(
                          label: 'Back to Log In',
                          onPressed: () => context.pop(),
                        ),
                      ],
                    )
                  : Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: AppSpacing.sm),
                          Text('Reset Password', style: AppTypography.h1),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Enter your account email and we will send you instructions to regain access.',
                            style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          if (state.errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.errorContainer,
                                borderRadius: BorderRadius.circular(AppRadii.chip),
                              ),
                              child: Text(
                                state.errorMessage!,
                                style: AppTypography.caption.copyWith(color: AppColors.error),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                          ],

                          MbTextField(
                            controller: _emailController,
                            label: 'Email Address',
                            hint: 'name@example.com',
                            isRequired: true,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            prefixIcon: Icons.email_outlined,
                            validator: Validators.email,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          MbButton(
                            label: 'Send Reset Link',
                            isLoading: state.status.isSubmitting,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
