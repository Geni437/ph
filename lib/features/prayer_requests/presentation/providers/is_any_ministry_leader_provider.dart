import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../../ministries/presentation/providers/ministries_provider.dart';

part 'is_any_ministry_leader_provider.g.dart';

/// Derived from the already-fetched `ministriesProvider` list, the same
/// "derive from an already-fetched list" shape `filteredMinistriesProvider`
/// uses — not a new query. Purely a UX gate for showing the "Review
/// Requests" nav entry; RLS is what actually enforces review-queue
/// visibility.
@riverpod
bool isAnyMinistryLeader(Ref ref) {
  final String currentUserId = ref.watch(currentUserIdProvider);
  final ministries = ref.watch(ministriesProvider).value ?? const [];
  return ministries.any((ministry) => ministry.leaderId == currentUserId);
}
