import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import 'admin_live_stream_provider.dart';

part 'live_tv_program_delete_view_model.g.dart';

@riverpod
class LiveTvProgramDeleteViewModel extends _$LiveTvProgramDeleteViewModel {
  @override
  AsyncValue<void> build(String programId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(churchHubRepositoryProvider);
    final result = await repository.deleteLiveTvProgram(programId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminLiveTvProgramsProvider);
  }
}
