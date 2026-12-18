import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_data_source.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._remoteDataSource);

  final NotificationsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<AppNotification>>> getNotifications() async {
    try {
      final models = await _remoteDataSource.getNotifications();
      return Ok(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<AppNotification>> markAsRead(String id) async {
    try {
      final model = await _remoteDataSource.markAsRead(id);
      return Ok(model.toEntity());
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> markAllAsRead() async {
    try {
      await _remoteDataSource.markAllAsRead();
      return const Ok(null);
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<AppNotification>> addNotification({
    required String title,
    required String message,
    required NotificationType type,
    String? targetRoute,
  }) async {
    try {
      final model = await _remoteDataSource.addNotification(
        title: title,
        message: message,
        type: type,
        targetRoute: targetRoute,
      );
      return Ok(model.toEntity());
    } catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }
}
