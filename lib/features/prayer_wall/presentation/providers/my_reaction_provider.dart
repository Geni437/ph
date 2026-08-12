import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/prayer_wall_repository_impl.dart';

part 'my_reaction_provider.g.dart';

/// Whether the signed-in user has already reacted to one post. Family-
/// keyed by `postId`, the same shape `myRsvpProvider`/`myMembershipProvider`
/// use.
@riverpod
Future<bool> myReaction(Ref ref, String postId) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(prayerWallRepositoryProvider);
  final result = await repository.getMyReaction(
    postId: postId,
    userId: userId,
  );
  return result.fold((failure) => throw failure, (data) => data);
}
