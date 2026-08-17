import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/notifications_repository_impl.dart';
import 'admin_notifications_provider.dart';

part 'notification_delete_view_model.g.dart';

/// Family-keyed by notification id, so one row's delete can show a
/// loading state without freezing every other row's delete button too.
@riverpod
class NotificationDeleteViewModel extends _$NotificationDeleteViewModel {
  @override
  AsyncValue<void> build(String notificationId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(notificationsRepositoryProvider);
    final result = await repository.deleteNotification(notificationId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminNotificationsProvider);
  }
}
