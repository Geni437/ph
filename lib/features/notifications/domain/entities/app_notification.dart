import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_notification.freezed.dart';

/// A read-only view of an admin-authored broadcast, scoped to what the
/// signed-in member is allowed to see — RLS on `notifications` already
/// filters to due, role-matching rows (see migration
/// `00033_notifications_rls_policies.sql`), so no client-side filtering
/// is needed here.
@freezed
sealed class AppNotification with _$AppNotification {
  const factory AppNotification({
    required String id,
    required String title,
    required String body,
    required DateTime scheduledFor,
  }) = _AppNotification;
}
