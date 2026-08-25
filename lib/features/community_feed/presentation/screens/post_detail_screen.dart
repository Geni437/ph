import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../domain/entities/community_comment.dart';
import '../../domain/entities/community_post.dart';
import '../providers/comment_form_view_model.dart';
import '../providers/feed_posts_provider.dart';
import '../providers/post_comments_provider.dart';
import '../widgets/community_comment_tile.dart';
import '../widgets/community_post_tile.dart';

class PostDetailScreen extends ConsumerWidget {
  const PostDetailScreen({required this.postId, super.key});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPosts = ref.watch(feedPostsProvider);
    final asyncComments = ref.watch(postCommentsProvider(postId));

    return PremiumScaffold(
      title: 'Post',
      body: asyncPosts.when(
        data: (posts) {
          CommunityPost? post;
          for (final p in posts) {
            if (p.id == postId) {
              post = p;
              break;
            }
          }
          if (post == null) {
            return const Center(child: Text('This post was removed.'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: MaxWidthCenter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommunityPostTile(post: post),
                  const SizedBox(height: AppSpacing.xxl),
                  Text('Comments', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  asyncComments.when(
                    data: (comments) {
                      if (comments.isEmpty) {
                        return const Text('No comments yet.');
                      }
                      return Column(
                        children: [
                          for (final CommunityComment comment in comments)
                            CommunityCommentTile(comment: comment),
                        ],
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) => const Text("Couldn't load comments."),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _CommentComposer(postId: postId),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(feedPostsProvider),
            child: const Text('Retry'),
          ),
        ),
      ),
    );
  }
}

class _CommentComposer extends ConsumerStatefulWidget {
  const _CommentComposer({required this.postId});

  final String postId;

  @override
  ConsumerState<_CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends ConsumerState<_CommentComposer> {
  final TextEditingController _body = TextEditingController();

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String body = _body.text.trim();
    if (body.isEmpty) return;

    final notifier = ref.read(commentFormViewModelProvider(widget.postId).notifier);
    await notifier.submit(body);

    if (!mounted) return;
    final state = ref.read(commentFormViewModelProvider(widget.postId));
    if (state.hasError) {
      final Object error = state.error!;
      final String failureText = error is Failure
          ? failureMessage(error)
          : 'Something went wrong. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureText)),
      );
      return;
    }
    _body.clear();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSubmitting = ref.watch(
      commentFormViewModelProvider(widget.postId).select((s) => s.isLoading),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: PremiumTextField(
            label: 'Add a comment',
            controller: _body,
            enabled: !isSubmitting,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        PremiumButton(
          label: 'Send',
          isLoading: isSubmitting,
          onPressed: isSubmitting ? null : _submit,
        ),
      ],
    );
  }
}
