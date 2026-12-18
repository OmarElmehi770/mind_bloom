import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../children/presentation/cubit/children_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState.user;
    final childrenState = context.watch<ChildrenCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Account & Family'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mother Profile Card
            MbCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primaryContainer,
                    child: Text(
                      user?.fullName.isNotEmpty == true
                          ? user!.fullName[0].toUpperCase()
                          : 'M',
                      style: AppTypography.h1.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'Nour El-Din',
                          style: AppTypography.h2,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? 'nour.eldin@example.com',
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 14, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Text(
                              'Cairo, Egypt (EGP)',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Children Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('My Children', style: AppTypography.h3),
                TextButton.icon(
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Child'),
                  onPressed: () => context.push(AppRoutes.childrenNew),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            if (childrenState.children.isEmpty)
              MbCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  'No children added yet.',
                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                ),
              )
            else
              ...childrenState.children.map((child) {
                final isSelected = child.id == childrenState.activeChild?.id;
                return Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: InkWell(
                    onTap: () => context.push(
                      AppRoutes.childProfile.replaceAll(':id', child.id),
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    child: MbCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      color: isSelected
                          ? AppColors.primaryContainer.withValues(alpha: 0.25)
                          : AppColors.surface,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: isSelected
                                ? AppColors.primary
                                : AppColors.secondary.withValues(alpha: 0.3),
                            child: Icon(
                              Icons.child_care,
                              color: isSelected ? Colors.white : AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      child.name,
                                      style: AppTypography.body.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (isSelected) ...[
                                      const SizedBox(width: AppSpacing.xs),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius: BorderRadius.circular(AppRadii.pill),
                                        ),
                                        child: const Text(
                                          'Active',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  'Born: ${child.dateOfBirth.day}/${child.dateOfBirth.month}/${child.dateOfBirth.year} · ${child.sex.displayName.toUpperCase()}',
                                  style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            const SizedBox(height: AppSpacing.xl),

            // Navigation Hub Menu
            Text('Preferences & Portal Hub', style: AppTypography.h3),
            const SizedBox(height: AppSpacing.sm),

            MbCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _buildMenuItem(
                    icon: Icons.assignment_turned_in_outlined,
                    iconColor: AppColors.primaryDark,
                    title: 'Treatment Plans & Invoices',
                    subtitle: 'Review specialist therapy plans, approve & pay EGP invoices',
                    onTap: () => context.push(AppRoutes.treatmentPlans),
                  ),
                  const Divider(height: 1),
                  _buildMenuItem(
                    icon: Icons.receipt_long_outlined,
                    iconColor: AppColors.calAppointment,
                    title: 'My Marketplace Orders',
                    subtitle: 'Order tracking, delivery status & product reviews',
                    onTap: () => context.push(AppRoutes.orders),
                  ),
                  const Divider(height: 1),
                  _buildMenuItem(
                    icon: Icons.notifications_outlined,
                    iconColor: AppColors.warning,
                    title: 'Notifications Center',
                    subtitle: 'View activity alerts, bookings & announcements',
                    onTap: () => context.push(AppRoutes.notifications),
                  ),
                  const Divider(height: 1),
                  _buildMenuItem(
                    icon: Icons.shield_outlined,
                    iconColor: AppColors.success,
                    title: 'Privacy & Specialist Consent Center',
                    subtitle: 'Manage and revoke clinical data sharing permissions (FR-09)',
                    onTap: () => context.push(AppRoutes.specialistConsents),
                  ),
                  const Divider(height: 1),
                  _buildMenuItem(
                    icon: Icons.medical_services_outlined,
                    iconColor: AppColors.primary,
                    title: 'Verified Specialists Directory',
                    subtitle: 'Browse and book licensed developmental doctors',
                    onTap: () => context.push(AppRoutes.specialists),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Egypt Emergency Hotlines Box
            MbCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              color: AppColors.error.withValues(alpha: 0.08),
              child: Row(
                children: [
                  const Icon(Icons.emergency, color: AppColors.error, size: 28),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Egypt Emergency Hotlines',
                          style: AppTypography.body.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.error,
                          ),
                        ),
                        Text(
                          'Ambulance: 123 · Emergency Police: 122 · Poison Center',
                          style: AppTypography.caption.copyWith(color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Logout Button
            Center(
              child: TextButton.icon(
                icon: const Icon(Icons.logout, color: AppColors.error),
                label: const Text(
                  'Sign Out of MindBloom',
                  style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
                ),
                onPressed: () => _showLogoutDialog(context),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(title, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
      trailing: const Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out of MindBloom?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<AuthCubit>().logout();
            },
            child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
