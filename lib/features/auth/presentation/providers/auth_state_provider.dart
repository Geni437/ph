import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_status.dart';

part 'auth_state_provider.g.dart';

/// The single source of truth routing reacts to. `keepAlive` so the
/// subscription (and therefore session-restore state) survives across
/// screen navigation rather than being torn down and re-subscribed.
@Riverpod(keepAlive: true)
Stream<AuthStatus> authStateChanges(Ref ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges;
}
