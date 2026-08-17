import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../data/repositories/admin_users_repository_impl.dart';
import 'admin_users_provider.dart';

part 'user_role_view_model.g.dart';

/// Family-keyed by user id, so one row's role change can show a loading
/// state without freezing every other row's toggle too.
@riverpod
class UserRoleViewModel extends _$UserRoleViewModel {
  @override
  AsyncValue<void> build(String userId) => const AsyncData(null);

  Future<void> updateRole(UserRole role) async {
    state = const AsyncLoading();
    final repository = ref.read(adminUsersRepositoryProvider);
    final result = await repository.updateUserRole(userId: userId, role: role);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminUsersProvider);
  }
}
