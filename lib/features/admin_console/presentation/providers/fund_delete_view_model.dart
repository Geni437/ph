import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../giving/data/repositories/giving_repository_impl.dart';
import 'admin_funds_provider.dart';

part 'fund_delete_view_model.g.dart';

@riverpod
class FundDeleteViewModel extends _$FundDeleteViewModel {
  @override
  AsyncValue<void> build(String fundId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(givingRepositoryProvider);
    final result = await repository.deleteFund(fundId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminFundsProvider);
  }
}
