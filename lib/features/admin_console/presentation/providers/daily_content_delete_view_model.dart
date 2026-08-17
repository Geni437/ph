import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import 'admin_prophetic_content_provider.dart';

part 'daily_content_delete_view_model.g.dart';

@riverpod
class DailyContentDeleteViewModel extends _$DailyContentDeleteViewModel {
  @override
  AsyncValue<void> build(String contentId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(churchHubRepositoryProvider);
    final result = await repository.deleteDailyContent(contentId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminDailyContentProvider);
  }
}
