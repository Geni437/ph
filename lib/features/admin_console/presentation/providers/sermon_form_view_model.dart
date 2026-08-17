import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../live_church/data/repositories/live_church_repository_impl.dart';
import 'admin_sermons_provider.dart';

part 'sermon_form_view_model.g.dart';

/// Backs both creating a new sermon/podcast and editing an existing one.
/// Only whether an id is passed to `save` decides which repository method
/// runs — the same shape `CatalogFormViewModel` established.
@riverpod
class SermonFormViewModel extends _$SermonFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save({required Map<String, dynamic> data, String? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(liveChurchRepositoryProvider);
    final result = id == null
        ? await repository.createSermon(data)
        : await repository.updateSermon(id, data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminSermonsProvider);
  }
}
