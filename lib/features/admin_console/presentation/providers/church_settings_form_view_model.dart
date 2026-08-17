import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/church_settings_repository_impl.dart';
import 'admin_church_settings_provider.dart';

part 'church_settings_form_view_model.g.dart';

/// `church_settings` is a singleton row — this view model only ever
/// updates it, the same "no id needed" reasoning
/// `LiveStreamStatusFormViewModel` uses for `live_stream_status`.
@riverpod
class ChurchSettingsFormViewModel extends _$ChurchSettingsFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save(Map<String, dynamic> data) async {
    state = const AsyncLoading();
    final repository = ref.read(churchSettingsRepositoryProvider);
    final result = await repository.updateChurchSettings(data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminChurchSettingsProvider);
  }
}
