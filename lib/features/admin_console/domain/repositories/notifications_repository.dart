import '../../../../core/error/result.dart';
import '../entities/app_notification.dart';

abstract class NotificationsRepository {
  /// Every notification regardless of `scheduled_for` — an admin sees
  /// future-scheduled drafts too, unlike a member (RLS `notifications_admin_all`).
  Future<Result<List<AppNotification>>> getAllNotifications();

  Future<Result<void>> createNotification(Map<String, dynamic> data);

  Future<Result<void>> updateNotification(String id, Map<String, dynamic> data);

  Future<Result<void>> deleteNotification(String id);
}
