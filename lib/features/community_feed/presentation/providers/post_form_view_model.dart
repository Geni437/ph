import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/community_feed_repository_impl.dart';
import 'feed_posts_provider.dart';

part 'post_form_view_model.g.dart';

/// Composing a new post. A one-shot, non-family provider — only one
/// composer is on screen at a time.
@riverpod
class PostFormViewModel extends _$PostFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({String? body, String? imageUrl}) async {
    state = const AsyncLoading();
    final authorId = ref.read(currentUserIdProvider);
    final repository = ref.read(communityFeedRepositoryProvider);
    final result = await repository.createPost(
      authorId: authorId,
      body: body,
      imageUrl: imageUrl,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(feedPostsProvider);
  }
}
