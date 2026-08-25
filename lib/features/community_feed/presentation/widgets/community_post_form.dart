import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_image_picker_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../providers/post_form_view_model.dart';

const String _communityFeedImagesBucket = 'community-feed-images';

/// Self-contained composer: text + optional image, at least one
/// required — same "owns its own field state" pattern
/// `DreamEntryForm`/`RequestCallForm` use.
class CommunityPostForm extends ConsumerStatefulWidget {
  const CommunityPostForm({required this.onSubmitted, super.key});

  final VoidCallback onSubmitted;

  @override
  ConsumerState<CommunityPostForm> createState() => _CommunityPostFormState();
}

class _CommunityPostFormState extends ConsumerState<CommunityPostForm> {
  final TextEditingController _body = TextEditingController();
  final TextEditingController _imageUrl = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _body.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String body = _body.text.trim();
    final String imageUrl = _imageUrl.text.trim();
    if (body.isEmpty && imageUrl.isEmpty) {
      setState(() => _errorText = 'Add a photo or write something to post.');
      return;
    }
    setState(() => _errorText = null);

    final notifier = ref.read(postFormViewModelProvider.notifier);
    await notifier.submit(
      body: body.isEmpty ? null : body,
      imageUrl: imageUrl.isEmpty ? null : imageUrl,
    );

    if (!mounted) return;
    final state = ref.read(postFormViewModelProvider);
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

    widget.onSubmitted();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSubmitting = ref.watch(
      postFormViewModelProvider.select((state) => state.isLoading),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(
          label: 'Share something with the church',
          hint: "What's on your mind...",
          controller: _body,
          maxLines: 5,
          errorText: _errorText,
          enabled: !isSubmitting,
        ),
        const SizedBox(height: AppSpacing.lg),
        // storageFolder is the uploader's own user id, matching the
        // "<user_id>/<timestamp>.<ext>" path the storage RLS policy
        // requires (community_feed_images_self_insert checks
        // auth.uid() against the path's first folder segment).
        PremiumImagePickerField(
          label: 'Photo (optional)',
          controller: _imageUrl,
          storageFolder: ref.watch(currentUserIdProvider),
          bucket: _communityFeedImagesBucket,
        ),
        const SizedBox(height: AppSpacing.xxl),
        PremiumButton(
          label: 'Post',
          isLoading: isSubmitting,
          onPressed: isSubmitting ? null : _submit,
        ),
      ],
    );
  }
}
