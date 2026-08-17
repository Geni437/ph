import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import 'admin_prophetic_content_provider.dart';

part 'prayer_focus_form_view_model.g.dart';

@riverpod
class PrayerFocusFormViewModel extends _$PrayerFocusFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save({required Map<String, dynamic> data, String? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(churchHubRepositoryProvider);
    final result = id == null
        ? await repository.createPrayerFocus(data)
        : await repository.updatePrayerFocus(id, data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminPrayerFocusProvider);
  }
}
