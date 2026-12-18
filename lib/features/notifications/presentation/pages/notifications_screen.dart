import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_choice_chip.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../domain/entities/app_notification.dart';
import '../cubit/notifications_cubit.dart';
import '../cubit/notifications_state.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationsCubit>().loadNotifications();
  }

  IconData _iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.appointment:
        return Icons.calendar_today_rounded;
      case NotificationType.order:
        return Icons.local_shipping_rounded;
      case NotificationType.community:
        return Icons.forum_rounded;
      case NotificationType.consent:
        return Icons.shield_outlined;
      case NotificationType.general:
        return Icons.notifications_none_rounded;
    }
  }

  Color _colorForType(NotificationType type) {
    switch (type) {
      case NotificationType.appointment:
        return AppColors.calAppointment;
      case NotificationType.order:
        return AppColors.secondary;
      case NotificationType.community:
        return AppColors.primary;
      case NotificationType.consent:
        return AppColors.success;
      case NotificationType.general:
        return AppColors.textPrimary;
    }
  }

  String _formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${dt.month}/${dt.day}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              if (state.unreadCount == 0) return const SizedBox.shrink();
              return TextButton(
                onPressed: () {
                  context.read<NotificationsCubit>().markAllAsRead();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All notifications marked as read')),
                  );
                },
                child: const Text('Mark All Read'),
              );
            },
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          if (state.status == NotificationsStatus.loading && state.notifications.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final notifications = state.filteredNotifications;

          return Column(
            children: [
              // Filter Chips
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      MbChoiceChip(
                        label: 'All (${state.notifications.length})',
                        selected: state.selectedFilter == 'all',
                        onSelected: (_) => context.read<NotificationsCubit>().filterByType('all'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      MbChoiceChip(
                        label: 'Unread (${state.unreadCount})',
                        selected: state.selectedFilter == 'unread',
                        onSelected: (_) => context.read<NotificationsCubit>().filterByType('unread'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      MbChoiceChip(
                        label: 'Consultations',
                        selected: state.selectedFilter == 'appointment',
                        onSelected: (_) => context.read<NotificationsCubit>().filterByType('appointment'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      MbChoiceChip(
                        label: 'Orders',
                        selected: state.selectedFilter == 'order',
                        onSelected: (_) => context.read<NotificationsCubit>().filterByType('order'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      MbChoiceChip(
                        label: 'Community',
                        selected: state.selectedFilter == 'community',
                        onSelected: (_) => context.read<NotificationsCubit>().filterByType('community'),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),

              // Notifications List
              Expanded(
                child: notifications.isEmpty
                    ? RefreshIndicator(
                        onRefresh: () => context.read<NotificationsCubit>().loadNotifications(),
                        child: ListView(
                          children: const [
                            SizedBox(height: 80),
                            EmptyState(
                              icon: Icons.notifications_none_rounded,
                              title: 'No Notifications',
                              message: 'You have no notifications in this category.',
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => context.read<NotificationsCubit>().loadNotifications(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: notifications.length,
                          itemBuilder: (context, index) {
                            final notif = notifications[index];
                            final icon = _iconForType(notif.type);
                            final color = _colorForType(notif.type);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.md),
                              child: MbCard(
                                color: notif.isRead ? AppColors.surface : AppColors.surface,
                                border: notif.isRead
                                    ? null
                                    : Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.5),
                                onTap: () {
                                  if (!notif.isRead) {
                                    context.read<NotificationsCubit>().markAsRead(notif.id);
                                  }
                                  if (notif.targetRoute != null && notif.targetRoute!.isNotEmpty) {
                                    context.push(notif.targetRoute!);
                                  }
                                },
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(AppRadii.md),
                                      ),
                                      child: Icon(icon, color: color, size: 22),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  notif.title,
                                                  style: AppTypography.label.copyWith(
                                                    fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                _formatTimestamp(notif.timestamp),
                                                style: AppTypography.caption.copyWith(
                                                  color: AppColors.textSecondary,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            notif.message,
                                            style: AppTypography.caption.copyWith(
                                              color: notif.isRead ? AppColors.textSecondary : AppColors.textPrimary,
                                              height: 1.35,
                                            ),
                                          ),
                                          if (notif.targetRoute != null) ...[
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                Text(
                                                  'Tap to view details',
                                                  style: AppTypography.caption.copyWith(
                                                    color: AppColors.primary,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                const Icon(
                                                  Icons.arrow_forward_rounded,
                                                  size: 12,
                                                  color: AppColors.primary,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (!notif.isRead) ...[
                                      const SizedBox(width: AppSpacing.xs),
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
