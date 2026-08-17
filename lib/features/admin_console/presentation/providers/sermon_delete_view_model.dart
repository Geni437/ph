import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../live_church/data/repositories/live_church_repository_impl.dart';
import 'admin_sermons_provider.dart';

part 'sermon_delete_view_model.g.dart';

/// Family-keyed by sermon id, so one row's delete can show a loading
/// state without freezing every other row's delete button too.
@riverpod
class SermonDeleteViewModel extends _$SermonDeleteViewModel {
  @override
  AsyncValue<void> build(String sermonId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(liveChurchRepositoryProvider);
    final result = await repository.deleteSermon(sermonId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminSermonsProvider);
  }
}
