import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../church_hub/data/repositories/church_hub_repository_impl.dart';
import 'admin_prophetic_content_provider.dart';

part 'daily_content_form_view_model.g.dart';

@riverpod
class DailyContentFormViewModel extends _$DailyContentFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save({required Map<String, dynamic> data, String? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(churchHubRepositoryProvider);
    final result = id == null
        ? await repository.createDailyContent(data)
        : await repository.updateDailyContent(id, data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminDailyContentProvider);
  }
}
