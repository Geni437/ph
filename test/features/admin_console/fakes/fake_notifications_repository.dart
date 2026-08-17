import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/admin_console/domain/entities/app_notification.dart';
import 'package:kingdom_platform/features/admin_console/domain/repositories/notifications_repository.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';

final AppNotification testNotification = AppNotification(
  id: 'n1',
  title: 'Sunday Service Reminder',
  body: 'Join us at 9am and 11am this Sunday.',
  scheduledFor: DateTime(2026, 1, 5),
  createdAt: DateTime(2026, 1, 3),
);

final AppNotification testScheduledNotification = AppNotification(
  id: 'n2',
  title: 'New Sermon Series',
  body: 'A new series starts next week.',
  scheduledFor: DateTime(2099, 1, 5),
  createdAt: DateTime(2026, 1, 3),
  targetRole: UserRole.member,
);

/// Hand-written test double — same pattern as `FakeMinistriesRepository`.
class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<AppNotification> notificationsToReturn = [
    testNotification,
    testScheduledNotification,
  ];
  ({String? id, Map<String, dynamic> data})? lastSaveArgs;
  String? lastDeletedNotificationId;

  @override
  Future<Result<List<AppNotification>>> getAllNotifications() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(notificationsToReturn);
  }

  @override
  Future<Result<void>> createNotification(Map<String, dynamic> data) async {
    lastSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateNotification(
    String id,
    Map<String, dynamic> data,
  ) async {
    lastSaveArgs = (id: id, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteNotification(String id) async {
    lastDeletedNotificationId = id;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}
