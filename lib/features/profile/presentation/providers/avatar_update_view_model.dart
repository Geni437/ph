import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../../../core/widgets/avatar_picker.dart';
import '../../data/repositories/profile_repository_impl.dart';
import 'current_profile_provider.dart';

part 'avatar_update_view_model.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

/// Uploads a newly-picked profile photo and points `profiles.avatar_url`
/// at it. Unlike registration's best-effort upload (the account is
/// already created there, so a failure shouldn't block sign-up), a
/// failure here is a real, surfaced error — the member explicitly asked
/// to change their photo.
@riverpod
class AvatarUpdateViewModel extends _$AvatarUpdateViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> updateAvatar({required String userId, required XFile file}) async {
    state = const AsyncLoading();
    final client = ref.read(supabaseClientProvider);
    if (client == null) {
      state = AsyncError(_notConfiguredFailure, StackTrace.current);
      return;
    }
    try {
      final String url = await uploadAvatarImage(
        client: client,
        userId: userId,
        file: file,
      );
      final result = await ref
          .read(profileRepositoryProvider)
          .updateAvatarUrl(userId, url);
      state = result.fold(
        (failure) => AsyncError(failure, StackTrace.current),
        (_) => const AsyncData(null),
      );
      if (result.isSuccess) ref.invalidate(currentProfileProvider);
    } on Object catch (e) {
      state = AsyncError(ExceptionMapper.toFailure(e), StackTrace.current);
    }
  }
}
