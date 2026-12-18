import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_logo.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../calendar/presentation/cubit/calendar_cubit.dart';
import '../../../children/presentation/cubit/children_cubit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    // Artificial minimum display time so the logo animation plays smoothly
    await Future.wait([
      Future<void>.delayed(const Duration(milliseconds: 1200)),
      context.read<AuthCubit>().restoreSession(),
    ]);

    if (!mounted) return;

    final authState = context.read<AuthCubit>().state;
    if (authState.status == AuthStatus.authenticated && authState.user != null) {
      await context.read<ChildrenCubit>().load(authState.user!.id);
      if (!mounted) return;
      try {
        context.read<CalendarCubit>().loadEvents();
      } catch (_) {}
      final childrenState = context.read<ChildrenCubit>().state;
      if (childrenState.hasChildren) {
        context.go(AppRoutes.home);
      } else {
        context.go(AppRoutes.addChildOnboarding);
      }
    } else {
      context.go(AppRoutes.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MbLogo(size: 88, showWordmark: true)
                .animate()
                .scale(duration: 600.ms, curve: Curves.easeOutBack)
                .fadeIn(duration: 400.ms),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Early Childhood Development Companion',
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
            const SizedBox(height: AppSpacing.xxl),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppColors.primary,
              ),
            ).animate().fadeIn(delay: 500.ms, duration: 300.ms),
          ],
        ),
      ),
    );
  }
}
