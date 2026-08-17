import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import 'admin_live_stream_provider.dart';

part 'service_time_delete_view_model.g.dart';

@riverpod
class ServiceTimeDeleteViewModel extends _$ServiceTimeDeleteViewModel {
  @override
  AsyncValue<void> build(String serviceTimeId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(churchHubRepositoryProvider);
    final result = await repository.deleteServiceTime(serviceTimeId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminServiceTimesProvider);
  }
}
