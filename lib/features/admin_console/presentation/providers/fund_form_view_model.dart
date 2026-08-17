import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../giving/data/repositories/giving_repository_impl.dart';
import 'admin_funds_provider.dart';

part 'fund_form_view_model.g.dart';

@riverpod
class FundFormViewModel extends _$FundFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save({required Map<String, dynamic> data, String? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(givingRepositoryProvider);
    final result = id == null
        ? await repository.createFund(data)
        : await repository.updateFund(id, data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminFundsProvider);
  }
}
