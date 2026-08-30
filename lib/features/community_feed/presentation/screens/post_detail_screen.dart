import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final asyncPosts = ref.watch(feedPostsProvider);
    final asyncComments = ref.watch(postCommentsProvider(postId));

    return PremiumScaffold(
      title: 'Post',
      backgroundColor: scheme.surfaceContainerLow,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: scheme.surface,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: _CommentComposer(postId: postId),
        ),
      ),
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
                  const SizedBox(height: AppSpacing.lg),
                  asyncComments.when(
                    data: (comments) {
                      if (comments.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                          child: Center(
                            child: Text(
                              'No comments yet — start the conversation.',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: [
                          for (final CommunityComment comment in comments)
                            CommunityCommentTile(comment: comment),
                        ],
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, stackTrace) => const Text("Couldn't load comments."),
                  ),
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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isSubmitting = ref.watch(
      commentFormViewModelProvider(widget.postId).select((s) => s.isLoading),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, maxHeight: 120),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: AppRadii.pillRadius,
            ),
            child: TextField(
              controller: _body,
              enabled: !isSubmitting,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Message…',
                border: InputBorder.none,
                isCollapsed: true,
              ).copyWith(contentPadding: const EdgeInsets.symmetric(vertical: 12)),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Material(
          color: scheme.primary,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: isSubmitting ? null : _submit,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              child: isSubmitting
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: scheme.onPrimary,
                      ),
                    )
                  : Icon(Icons.send_rounded, color: scheme.onPrimary, size: 20),
            ),
          ),
        ),
      ],
    );
  }
}
