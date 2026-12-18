import '../../domain/entities/app_notification.dart';

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.isRead,
    this.targetRoute,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      type: json['type'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isRead: (json['isRead'] as bool?) ?? false,
      targetRoute: json['targetRoute'] as String?,
    );
  }

  final String id;
  final String title;
  final String message;
  final String type;
  final DateTime timestamp;
  final bool isRead;
  final String? targetRoute;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'type': type,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
        'targetRoute': ?targetRoute,
      };

  AppNotification toEntity() => AppNotification(
        id: id,
        title: title,
        message: message,
        type: NotificationType.fromString(type),
        timestamp: timestamp,
        isRead: isRead,
        targetRoute: targetRoute,
      );
}
