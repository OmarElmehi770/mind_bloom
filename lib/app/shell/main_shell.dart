import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/mb_avatar.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/children/presentation/cubit/children_cubit.dart';
import '../../features/children/presentation/widgets/child_switcher_sheet.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../features/notifications/presentation/cubit/notifications_state.dart';
import '../router/routes.dart';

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
    final user = context.read<AuthCubit>().state.user;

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
                    initial: user?.firstName.characters.first.toUpperCase() ?? 'M',
                    size: 48,
                    colorIndex: 1,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.fullName ?? 'Mother', style: AppTypography.h3),
                        Text(
                          user?.email ?? '',
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              ListTile(
                leading: const Icon(Icons.manage_accounts_outlined, color: AppColors.primary),
                title: const Text('My Family & Account Hub'),
                subtitle: const Text('Children, address, orders, and emergency numbers'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.profile);
                },
              ),
              ListTile(
                leading: const Icon(Icons.storefront_outlined, color: AppColors.secondary),
                title: const Text('Partner Marketplace'),
                subtitle: const Text('Specialist-approved toys and developmental tools'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.marketplace);
                },
              ),
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined, color: AppColors.primary),
                title: const Text('My Orders'),
                subtitle: const Text('Track deliveries and leave product reviews'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.orders);
                },
              ),
              ListTile(
                leading: const Icon(Icons.palette_outlined, color: AppColors.primary),
                title: const Text('Design System Gallery'),
                subtitle: const Text('Inspect theme tokens & components'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.devComponents);
                },
              ),
              ListTile(
                leading: const Icon(Icons.child_care_rounded, color: AppColors.primary),
                title: const Text('Manage Children'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  ChildSwitcherSheet.show(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month_rounded, color: AppColors.primary),
                title: const Text('My Bookings & Consultations'),
                subtitle: const Text('Upcoming, rescheduled & past sessions'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.myBookings);
                },
              ),
              ListTile(
                leading: const Icon(Icons.medical_services_outlined, color: AppColors.primary),
                title: const Text('Specialists Directory'),
                subtitle: const Text('Find verified Egyptian specialists'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.specialists);
                },
              ),
              ListTile(
                leading: const Icon(Icons.lock_person_outlined, color: AppColors.primary),
                title: const Text('Privacy & Consent Manager'),
                subtitle: const Text('Per-child, per-specialist controls (FR-06, FR-07)'),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRoutes.consentManager);
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppColors.error),
                title: const Text('Log Out', style: TextStyle(color: AppColors.error)),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await context.read<AuthCubit>().logout();
                  if (context.mounted) {
                    context.read<ChildrenCubit>().clear();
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
        final activeChild = childrenState.activeChild;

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
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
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
                                    style: AppTypography.label.copyWith(fontSize: 15),
                                  ),
                                  const Icon(Icons.arrow_drop_down_rounded, size: 20),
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
              BlocBuilder<NotificationsCubit, NotificationsState>(
                builder: (context, notifState) {
                  final unread = notifState.unreadCount;
                  return IconButton(
                    tooltip: 'Notifications',
                    icon: unread > 0
                        ? Badge(
                            backgroundColor: AppColors.error,
                            label: Text('$unread'),
                            child: const Icon(Icons.notifications_outlined),
                          )
                        : const Icon(Icons.notifications_none_rounded),
                    onPressed: () => context.push(AppRoutes.notifications),
                  );
                },
              ),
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
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month_rounded),
                label: 'Calendar',
              ),
              NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined, color: AppColors.tertiaryDark),
                selectedIcon: Icon(Icons.auto_awesome_rounded, color: AppColors.tertiaryDark),
                label: 'Bloom AI',
              ),
              NavigationDestination(
                icon: Icon(Icons.extension_outlined),
                selectedIcon: Icon(Icons.extension_rounded),
                label: 'Activities',
              ),
              // NavigationDestination(
              //   icon: Icon(Icons.people_outline_rounded),
              //   selectedIcon: Icon(Icons.people_alt_rounded),
              //   label: 'Community',
              // ),
            ],
          ),
        ),
        );
      },
    );
  }
}
