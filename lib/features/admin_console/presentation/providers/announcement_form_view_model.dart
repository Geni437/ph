import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import 'admin_announcements_provider.dart';

part 'announcement_form_view_model.g.dart';

/// Backs both creating a new announcement and editing an existing one.
/// Only whether an id is passed to `save` decides which repository
/// method runs — the same shape `SermonFormViewModel` established.
@riverpod
class AnnouncementFormViewModel extends _$AnnouncementFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save({required Map<String, dynamic> data, String? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(churchHubRepositoryProvider);
    final result = id == null
        ? await repository.createAnnouncement(data)
        : await repository.updateAnnouncement(id, data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminAnnouncementsProvider);
  }
}
