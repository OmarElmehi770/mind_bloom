import '../../../../core/mock/mock_database.dart';
import '../../domain/entities/app_notification.dart';
import '../models/notification_model.dart';

abstract interface class NotificationsRemoteDataSource {
  Future<List<NotificationModel>> getNotifications();
  Future<NotificationModel> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<NotificationModel> addNotification({
    required String title,
    required String message,
    required NotificationType type,
    String? targetRoute,
  });
}

class NotificationsRemoteDataSourceImpl implements NotificationsRemoteDataSource {
  const NotificationsRemoteDataSourceImpl(this._db);

  final MockDatabase _db;

  @override
  Future<List<NotificationModel>> getNotifications() async {
    final list = _db.all('notifications');
    final models = list.map((json) => NotificationModel.fromJson(json)).toList();
    models.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return models;
  }

  @override
  Future<NotificationModel> markAsRead(String id) async {
    final record = _db.findById('notifications', id);
    if (record == null) {
      throw Exception('Notification not found: $id');
    }

    final updated = await _db.update('notifications', {
      ...record,
      'id': id,
      'isRead': true,
    });

    if (updated == null) {
      throw Exception('Failed to update notification: $id');
    }

    return NotificationModel.fromJson(updated);
  }

  @override
  Future<void> markAllAsRead() async {
    final list = _db.all('notifications');
    for (final item in list) {
      if (item['isRead'] != true) {
        await _db.update('notifications', {
          ...item,
          'isRead': true,
        });
      }
    }
  }

  @override
  Future<NotificationModel> addNotification({
    required String title,
    required String message,
    required NotificationType type,
    String? targetRoute,
  }) async {
    final id = 'notif_${DateTime.now().millisecondsSinceEpoch}';
    final json = {
      'id': id,
      'title': title,
      'message': message,
      'type': type.name,
      'timestamp': DateTime.now().toIso8601String(),
      'isRead': false,
      'targetRoute': ?targetRoute,
    };

    await _db.insert('notifications', json);
    return NotificationModel.fromJson(json);
  }
}
