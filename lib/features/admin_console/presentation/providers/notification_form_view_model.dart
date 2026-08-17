import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/notifications_repository_impl.dart';
import 'admin_notifications_provider.dart';

part 'notification_form_view_model.g.dart';

/// Backs both composing a new notification and editing an existing
/// (not-yet-due) one. Only whether an id is passed to `save` decides
/// which repository method runs — the same shape `SermonFormViewModel`
/// established.
@riverpod
class NotificationFormViewModel extends _$NotificationFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save({required Map<String, dynamic> data, String? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(notificationsRepositoryProvider);
    final result = id == null
        ? await repository.createNotification(data)
        : await repository.updateNotification(id, data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminNotificationsProvider);
  }
}
