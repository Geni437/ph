import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/community_feed_repository_impl.dart';

part 'my_post_like_provider.g.dart';

/// Whether the signed-in user has already liked this post — family-keyed
/// by `(postId, userId)`, same shape as prayer_wall's `myReactionProvider`.
@riverpod
Future<bool> myPostLike(Ref ref, String postId, String userId) async {
  final repository = ref.watch(communityFeedRepositoryProvider);
  final result = await repository.getMyLike(postId: postId, userId: userId);
  return result.fold((failure) => throw failure, (data) => data);
}
