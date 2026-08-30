import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../../../core/widgets/avatar_picker.dart';
import '../../../profile/data/repositories/profile_repository_impl.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';

part 'register_view_model_provider.g.dart';

@riverpod
class RegisterViewModel extends _$RegisterViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
    XFile? avatarFile,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    final result = await repository.signUp(
      email: email,
      password: password,
      displayName: displayName,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess && avatarFile != null) {
      final AppUser user = result.dataOrNull!;
      // Best-effort: the account is already created at this point, and a
      // failed photo upload shouldn't be reported as a failed
      // registration -- the member can always add a photo later from
      // their profile.
      await _uploadAvatarBestEffort(userId: user.id, file: avatarFile);
    }
  }

  Future<void> _uploadAvatarBestEffort({
    required String userId,
    required XFile file,
  }) async {
    final client = ref.read(supabaseClientProvider);
    if (client == null) return;
    try {
      final String url = await uploadAvatarImage(
        client: client,
        userId: userId,
        file: file,
      );
      await ref.read(profileRepositoryProvider).updateAvatarUrl(userId, url);
    } on Object {
      // Swallowed deliberately -- see the doc comment above.
    }
  }
}
