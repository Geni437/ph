import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../auth/domain/entities/auth_status.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/profile.dart';

part 'current_profile_provider.g.dart';

/// The signed-in user's `profiles` row. Throws the `Failure` on error so it
/// surfaces through this provider's own `AsyncValue.error` — the same
/// `Result<T>`-unwrapping pattern used by every Church Hub section provider.
@riverpod
Future<Profile> currentProfile(Ref ref) async {
  final AuthStatus? status = ref.watch(authStateChangesProvider).value;
  final userId = switch (status) {
    AuthStatusAuthenticated(:final user) => user.id,
    _ => null,
  };

  if (userId == null) {
    throw const Failure.unexpected(message: 'No signed-in user.');
  }

  final repository = ref.watch(profileRepositoryProvider);
  final result = await repository.getProfile(userId);
  return result.fold((failure) => throw failure, (profile) => profile);
}
