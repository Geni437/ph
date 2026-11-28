import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';

part 'admin_password_reset_view_model.g.dart';

/// Family-keyed by user id, same "one row's own loading state"
/// reasoning `UserRoleViewModel` documents. Reuses the exact same
/// `AuthRepository.sendPasswordResetEmail` the member-facing "Forgot
/// Password" screen calls — sending a reset email needs no elevated
/// privileges (it's the same public flow anyone can trigger for any
/// email), so no new Edge Function or admin API call is needed here.
@riverpod
class AdminPasswordResetViewModel extends _$AdminPasswordResetViewModel {
  @override
  AsyncValue<void> build(String userId) => const AsyncData(null);

  Future<void> sendResetEmail(String email) async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.sendPasswordResetEmail(email: email);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }
}
