import 'package:equatable/equatable.dart';
import '../../domain/entities/app_notification.dart';

enum NotificationsStatus { initial, loading, success, failure }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.notifications = const [],
    this.selectedFilter = 'all',
    this.errorMessage,
  });

  final NotificationsStatus status;
  final List<AppNotification> notifications;
  final String selectedFilter; // 'all', 'unread', 'appointment', 'order', 'community'
  final String? errorMessage;

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  List<AppNotification> get filteredNotifications {
    switch (selectedFilter) {
      case 'unread':
        return notifications.where((n) => !n.isRead).toList();
      case 'appointment':
        return notifications.where((n) => n.type == NotificationType.appointment).toList();
      case 'order':
        return notifications.where((n) => n.type == NotificationType.order).toList();
      case 'community':
        return notifications.where((n) => n.type == NotificationType.community).toList();
      case 'all':
      default:
        return notifications;
    }
  }

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? notifications,
    String? selectedFilter,
    String? errorMessage,
  }) =>
      NotificationsState(
        status: status ?? this.status,
        notifications: notifications ?? this.notifications,
        selectedFilter: selectedFilter ?? this.selectedFilter,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, notifications, selectedFilter, errorMessage];
}
