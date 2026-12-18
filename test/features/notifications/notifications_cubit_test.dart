import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/notifications/domain/entities/app_notification.dart';
import 'package:mommies_groub/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:mommies_groub/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:mommies_groub/features/notifications/presentation/cubit/notifications_state.dart';

class MockNotificationsRepository extends Mock implements NotificationsRepository {}

void main() {
  late MockNotificationsRepository mockRepository;
  late NotificationsCubit cubit;

  final sampleNotification1 = AppNotification(
    id: 'notif_1',
    title: 'Consultation Tomorrow',
    message: 'Your telehealth call with Dr. Mona El-Sayed is scheduled for 11:00 AM.',
    type: NotificationType.appointment,
    timestamp: DateTime.parse('2026-11-20 18:00:00'),
    isRead: false,
    targetRoute: '/telehealth/book_101',
  );

  final sampleNotification2 = AppNotification(
    id: 'notif_2',
    title: 'Order Shipped',
    message: 'Your sensory tools package is on its way.',
    type: NotificationType.order,
    timestamp: DateTime.parse('2026-11-20 14:00:00'),
    isRead: true,
    targetRoute: '/me/orders/ord_102',
  );

  setUpAll(() {
    registerFallbackValue(NotificationType.general);
  });

  setUp(() {
    mockRepository = MockNotificationsRepository();
    cubit = NotificationsCubit(mockRepository);
  });

  tearDown(() => cubit.close());

  group('NotificationsCubit', () {
    test('initial state has empty notifications and unreadCount 0', () {
      expect(cubit.state.status, NotificationsStatus.initial);
      expect(cubit.state.notifications, isEmpty);
      expect(cubit.state.unreadCount, 0);
    });

    test('loadNotifications emits success with notification list', () async {
      when(() => mockRepository.getNotifications())
          .thenAnswer((_) async => Ok([sampleNotification1, sampleNotification2]));

      await cubit.loadNotifications();

      expect(cubit.state.status, NotificationsStatus.success);
      expect(cubit.state.notifications.length, 2);
      expect(cubit.state.unreadCount, 1);
    });

    test('markAsRead updates notification to read', () async {
      when(() => mockRepository.getNotifications())
          .thenAnswer((_) async => Ok([sampleNotification1]));
      when(() => mockRepository.markAsRead('notif_1'))
          .thenAnswer((_) async => Ok(sampleNotification1.copyWith(isRead: true)));

      await cubit.loadNotifications();
      expect(cubit.state.unreadCount, 1);

      await cubit.markAsRead('notif_1');
      expect(cubit.state.unreadCount, 0);
      expect(cubit.state.notifications.first.isRead, isTrue);
    });

    test('markAllAsRead updates all notifications to read', () async {
      when(() => mockRepository.getNotifications())
          .thenAnswer((_) async => Ok([sampleNotification1]));
      when(() => mockRepository.markAllAsRead())
          .thenAnswer((_) async => const Ok(null));

      await cubit.loadNotifications();
      expect(cubit.state.unreadCount, 1);

      await cubit.markAllAsRead();
      expect(cubit.state.unreadCount, 0);
    });

    test('filterByType filters displayed list in state', () async {
      when(() => mockRepository.getNotifications())
          .thenAnswer((_) async => Ok([sampleNotification1, sampleNotification2]));

      await cubit.loadNotifications();
      expect(cubit.state.filteredNotifications.length, 2);

      cubit.filterByType('order');
      expect(cubit.state.selectedFilter, 'order');
      expect(cubit.state.filteredNotifications.length, 1);
      expect(cubit.state.filteredNotifications.first.id, 'notif_2');

      cubit.filterByType('All');
      expect(cubit.state.filteredNotifications.length, 2);
    });

    test('triggerNotification adds new notification to state', () async {
      final newNotif = AppNotification(
        id: 'notif_3',
        title: 'New Milestone Achieved',
        message: 'Adam completed 2-word combinations!',
        type: NotificationType.general,
        timestamp: DateTime.now(),
        isRead: false,
      );

      when(
        () => mockRepository.addNotification(
          title: any(named: 'title'),
          message: any(named: 'message'),
          type: any(named: 'type'),
          targetRoute: any(named: 'targetRoute'),
        ),
      ).thenAnswer((_) async => Ok(newNotif));

      await cubit.triggerNotification(
        title: 'New Milestone Achieved',
        message: 'Adam completed 2-word combinations!',
        type: NotificationType.general,
      );

      expect(cubit.state.notifications.length, 1);
      expect(cubit.state.notifications.first.id, 'notif_3');
      expect(cubit.state.unreadCount, 1);
    });
  });
}
