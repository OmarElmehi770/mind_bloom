import 'package:equatable/equatable.dart';

enum NotificationType {
  appointment('Consultation', 'event'),
  order('Marketplace Order', 'shopping_bag'),
  community('Community', 'forum'),
  consent('Consent & Privacy', 'shield'),
  general('MindBloom', 'notifications');

  const NotificationType(this.displayName, this.iconKey);
  final String displayName;
  final String iconKey;

  static NotificationType fromString(String type) {
    switch (type.toLowerCase()) {
      case 'appointment':
        return NotificationType.appointment;
      case 'order':
        return NotificationType.order;
      case 'community':
        return NotificationType.community;
      case 'consent':
        return NotificationType.consent;
      default:
        return NotificationType.general;
    }
  }
}

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.isRead,
    this.targetRoute,
  });

  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? targetRoute;

  AppNotification copyWith({
    bool? isRead,
  }) =>
      AppNotification(
        id: id,
        title: title,
        message: message,
        type: type,
        timestamp: timestamp,
        isRead: isRead ?? this.isRead,
        targetRoute: targetRoute,
      );

  @override
  List<Object?> get props => [id, title, message, type, timestamp, isRead, targetRoute];
}
