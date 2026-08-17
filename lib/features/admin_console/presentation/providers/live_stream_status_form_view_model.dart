import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import 'admin_live_stream_provider.dart';

part 'live_stream_status_form_view_model.g.dart';

/// `live_stream_status` is a singleton row — this view model only ever
/// updates it, the same "no id needed" reasoning `updateLiveStreamStatus`
/// itself documents.
@riverpod
class LiveStreamStatusFormViewModel extends _$LiveStreamStatusFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save(Map<String, dynamic> data) async {
    state = const AsyncLoading();
    final repository = ref.read(churchHubRepositoryProvider);
    final result = await repository.updateLiveStreamStatus(data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminLiveStreamStatusProvider);
  }
}
