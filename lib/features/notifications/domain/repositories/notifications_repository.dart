import '../../../../core/result/result.dart';
import '../entities/app_notification.dart';

abstract interface class NotificationsRepository {
  Future<Result<List<AppNotification>>> getNotifications();

  Future<Result<AppNotification>> markAsRead(String id);

  Future<Result<void>> markAllAsRead();

  Future<Result<AppNotification>> addNotification({
    required String title,
    required String message,
    required NotificationType type,
    String? targetRoute,
  });
}
