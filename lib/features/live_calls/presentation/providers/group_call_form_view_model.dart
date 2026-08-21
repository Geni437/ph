import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import 'group_call_detail_provider.dart';
import 'group_calls_provider.dart';

part 'group_call_form_view_model.g.dart';

/// Backs both creating a new session and editing an existing one — same
/// "id present -> update, else -> create" convention as
/// `MinistryFormViewModel`/`SermonFormViewModel`.
@riverpod
class GroupCallFormViewModel extends _$GroupCallFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save({required Map<String, dynamic> data, String? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(liveCallsRepositoryProvider);
    final result = id == null
        ? await repository.createGroupCall(data)
        : await repository.updateGroupCall(id, data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref.invalidate(groupCallsProvider);
      if (id != null) ref.invalidate(groupCallDetailProvider(id));
    }
  }
}
