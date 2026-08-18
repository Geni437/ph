import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/notifications/domain/entities/app_notification.dart';
import 'package:kingdom_platform/features/notifications/domain/repositories/notifications_repository.dart';

final AppNotification testTodayNotification = AppNotification(
  id: 'n1',
  title: 'Event reminder',
  body: 'Sunday Gathering starts tomorrow at 10:00 AM.',
  scheduledFor: DateTime.now(),
);

final AppNotification testEarlierNotification = AppNotification(
  id: 'n2',
  title: 'Building Fund update',
  body: "We've reached 68% of our goal.",
  scheduledFor: DateTime.now().subtract(const Duration(days: 3)),
);

/// Hand-written test double — same pattern as
/// `FakeGrowthTrackerRepository`.
class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<AppNotification> notificationsToReturn = [
    testTodayNotification,
    testEarlierNotification,
  ];

  @override
  Future<Result<List<AppNotification>>> getNotifications() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(notificationsToReturn);
  }
}
