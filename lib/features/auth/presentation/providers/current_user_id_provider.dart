import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/auth_status.dart';
import 'auth_state_provider.dart';

part 'current_user_id_provider.g.dart';

/// Shared by every provider (across features) that needs the signed-in
/// user's id — same `Failure`-throwing pattern as `currentProfileProvider`.
/// Originally lived in `live_church` (its first user); promoted here once
/// `giving` needed the exact same logic, since it's fundamentally an
/// auth-derived concern, not feature-specific.
@riverpod
String currentUserId(Ref ref) {
  final AuthStatus? status = ref.watch(authStateChangesProvider).value;
  return switch (status) {
    AuthStatusAuthenticated(:final user) => user.id,
    _ => throw const Failure.unexpected(message: 'No signed-in user.'),
  };
}
