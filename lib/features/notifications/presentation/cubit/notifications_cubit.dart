import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository) : super(const NotificationsState());

  final NotificationsRepository _repository;

  Future<void> loadNotifications() async {
    emit(state.copyWith(status: NotificationsStatus.loading));

    final result = await _repository.getNotifications();
    result.when(
      success: (data) => emit(state.copyWith(
        status: NotificationsStatus.success,
        notifications: data,
      )),
      failure: (failure) => emit(state.copyWith(
        status: NotificationsStatus.failure,
        errorMessage: failure.message,
      )),
    );
  }

  void filterByType(String filter) {
    emit(state.copyWith(selectedFilter: filter));
  }

  Future<void> markAsRead(String id) async {
    final result = await _repository.markAsRead(id);
    result.when(
      success: (updated) {
        final updatedList = state.notifications.map((n) {
          return n.id == updated.id ? updated : n;
        }).toList();
        emit(state.copyWith(notifications: updatedList));
      },
      failure: (_) {},
    );
  }

  Future<void> markAllAsRead() async {
    final result = await _repository.markAllAsRead();
    result.when(
      success: (_) {
        final updatedList = state.notifications.map((n) => n.copyWith(isRead: true)).toList();
        emit(state.copyWith(notifications: updatedList));
      },
      failure: (_) {},
    );
  }

  Future<void> triggerNotification({
    required String title,
    required String message,
    required NotificationType type,
    String? targetRoute,
  }) async {
    final result = await _repository.addNotification(
      title: title,
      message: message,
      type: type,
      targetRoute: targetRoute,
    );
    result.when(
      success: (newNotif) {
        emit(state.copyWith(
          notifications: [newNotif, ...state.notifications],
        ));
      },
      failure: (_) {},
    );
  }
}
