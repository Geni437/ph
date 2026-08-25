import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/community_feed_repository_impl.dart';
import '../../domain/entities/community_post.dart';

part 'feed_posts_provider.g.dart';

/// Every post, newest first — open to every authenticated member (RLS
/// grants open select).
@riverpod
Future<List<CommunityPost>> feedPosts(Ref ref) async {
  final repository = ref.watch(communityFeedRepositoryProvider);
  final result = await repository.getFeedPosts();
  return result.fold((failure) => throw failure, (data) => data);
}
