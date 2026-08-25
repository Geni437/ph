import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/community_feed_repository_impl.dart';
import '../../domain/entities/community_comment.dart';

part 'post_comments_provider.g.dart';

/// Every comment on one post, oldest first — family-keyed by `postId`.
@riverpod
Future<List<CommunityComment>> postComments(Ref ref, String postId) async {
  final repository = ref.watch(communityFeedRepositoryProvider);
  final result = await repository.getComments(postId);
  return result.fold((failure) => throw failure, (data) => data);
}
