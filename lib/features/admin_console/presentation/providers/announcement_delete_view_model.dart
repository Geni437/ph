import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import 'admin_announcements_provider.dart';

part 'announcement_delete_view_model.g.dart';

/// Family-keyed by announcement id, so one row's delete can show a
/// loading state without freezing every other row's delete button too.
@riverpod
class AnnouncementDeleteViewModel extends _$AnnouncementDeleteViewModel {
  @override
  AsyncValue<void> build(String announcementId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(churchHubRepositoryProvider);
    final result = await repository.deleteAnnouncement(announcementId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminAnnouncementsProvider);
  }
}
