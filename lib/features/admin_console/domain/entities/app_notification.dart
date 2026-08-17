import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../profile/domain/entities/profile.dart';

part 'app_notification.freezed.dart';

/// An admin-authored in-app broadcast — no Firebase/FCM involved, per
/// the client's explicit choice; a member simply sees it once
/// `scheduledFor` has passed, scoped to `targetRole` if set. See
/// migration `00032_create_notifications.sql`.
@freezed
sealed class AppNotification with _$AppNotification {
  const factory AppNotification({
    required String id,
    required String title,
    required String body,
    required DateTime scheduledFor,
    required DateTime createdAt,
    UserRole? targetRole,
  }) = _AppNotification;
}

extension AppNotificationX on AppNotification {
  bool get isSent => scheduledFor.isBefore(DateTime.now());
}
