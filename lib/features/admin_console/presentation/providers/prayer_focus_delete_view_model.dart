import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import 'admin_prophetic_content_provider.dart';

part 'prayer_focus_delete_view_model.g.dart';

@riverpod
class PrayerFocusDeleteViewModel extends _$PrayerFocusDeleteViewModel {
  @override
  AsyncValue<void> build(String focusId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(churchHubRepositoryProvider);
    final result = await repository.deletePrayerFocus(focusId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminPrayerFocusProvider);
  }
}
