import '../../../../core/error/result.dart';
import '../entities/app_notification.dart';

abstract class NotificationsRepository {
  /// Every notification the signed-in member is currently allowed to
  /// see — RLS does the due/role filtering server-side.
  Future<Result<List<AppNotification>>> getNotifications();
}
