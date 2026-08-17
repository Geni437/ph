import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../ministries/data/repositories/ministries_repository_impl.dart';
import 'admin_ministries_provider.dart';

part 'ministry_form_view_model.g.dart';

@riverpod
class MinistryFormViewModel extends _$MinistryFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save({required Map<String, dynamic> data, String? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(ministriesRepositoryProvider);
    final result = id == null
        ? await repository.createMinistry(data)
        : await repository.updateMinistry(id, data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminMinistriesProvider);
  }
}
