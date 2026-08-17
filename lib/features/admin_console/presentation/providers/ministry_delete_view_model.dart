import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../ministries/data/repositories/ministries_repository_impl.dart';
import 'admin_ministries_provider.dart';

part 'ministry_delete_view_model.g.dart';

@riverpod
class MinistryDeleteViewModel extends _$MinistryDeleteViewModel {
  @override
  AsyncValue<void> build(String ministryId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(ministriesRepositoryProvider);
    final result = await repository.deleteMinistry(ministryId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminMinistriesProvider);
  }
}
