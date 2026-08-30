import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/auth_repository_impl.dart';

part 'forgot_password_view_model_provider.g.dart';

@riverpod
class ForgotPasswordViewModel extends _$ForgotPasswordViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> sendResetEmail({required String email}) async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.sendPasswordResetEmail(email: email);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
  }

  /// Windows-only fallback: establishes the recovery session from a reset
  /// link the admin pasted in manually. Returns whether it succeeded so the
  /// screen can decide whether to navigate on to `ResetPasswordScreen`.
  Future<bool> submitResetLink(String link) async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.completePasswordResetFromLink(
      link: link,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    return result.isSuccess;
  }
}
