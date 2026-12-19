import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/children/presentation/cubit/children_cubit.dart';
import '../../features/children/presentation/cubit/children_state.dart';
import '../../features/children/presentation/widgets/child_switcher_sheet.dart';
import '../router/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';
import '../widgets/mb_avatar.dart';

class MainShell extends StatelessWidget {
  const MainShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _showProfileMenu(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final user = authState is AuthSuccess ? authState.user : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  MbAvatar(
                    initial:
                        user?.firstName.characters.first.toUpperCase() ?? 'M',
                    size: 48,
                    colorIndex: 1,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'Mother',
                          style: AppTypography.h3,
                        ),
                        Text(
                          user?.email ?? '',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              ListTile(
                leading: const Icon(
                  Icons.manage_accounts_outlined,
                  color: AppColors.primary,
                ),
                title: const Text('My Family & Account Hub'),
                subtitle: const Text(
                  'Children, profile, and emergency hotlines',
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.profile);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.child_care_rounded,
                  color: AppColors.primary,
                ),
                title: const Text('Manage Children'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  ChildSwitcherSheet.show(context);
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.error,
                ),
                title: const Text(
                  'Log Out',
                  style: TextStyle(color: AppColors.error),
                ),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  final authCubit = context.read<AuthCubit>();
                  final childrenCubit = context.read<ChildrenCubit>();
                  await authCubit.logout();
                  if (context.mounted) {
                    childrenCubit.clear();
                    context.go(AppRoutes.welcome);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChildrenCubit, ChildrenState>(
      builder: (context, childrenState) {
        final activeChild = childrenState is ChildrenSuccess
            ? childrenState.activeChild
            : null;

        return PopScope(
          canPop: navigationShell.currentIndex == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && navigationShell.currentIndex != 0) {
              navigationShell.goBranch(0);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              titleSpacing: AppSpacing.lg,
              title: activeChild == null
                  ? const Text('MindBloom')
                  : InkWell(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      onTap: () => ChildSwitcherSheet.show(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MbAvatar(
                              initial: activeChild.initial,
                              photoBytes: activeChild.photoBytes,
                              colorIndex: activeChild.avatarColorIndex,
                              size: 36,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      activeChild.name,
                                      style: AppTypography.label.copyWith(
                                        fontSize: 15,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_drop_down_rounded,
                                      size: 20,
                                    ),
                                  ],
                                ),
                                Text(
                                  activeChild.ageLabel,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
              actions: [
                IconButton(
                  tooltip: 'My Profile & Settings',
                  icon: const Icon(Icons.account_circle_outlined),
                  onPressed: () => _showProfileMenu(context),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ),
            body: navigationShell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onTap,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.checklist_outlined),
                  selectedIcon: Icon(Icons.checklist_rounded),
                  label: 'Milestones',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month_rounded),
                  label: 'Calendar',
                ),
                NavigationDestination(
                  icon: Icon(
                    Icons.auto_awesome_outlined,
                    color: AppColors.tertiaryDark,
                  ),
                  selectedIcon: Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.tertiaryDark,
                  ),
                  label: 'Bloom AI',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
