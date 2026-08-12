import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../providers/submit_wall_post_view_model.dart';

/// The compose form: a message and an anonymous toggle — no ministry
/// tag, unlike Phase 7's `PrayerRequestForm` (wall posts aren't tied to
/// a ministry). Self-contained — owns its own field state and submit
/// handling, the same pattern `PrayerRequestForm` established.
class PrayerWallPostForm extends ConsumerStatefulWidget {
  const PrayerWallPostForm({this.onSubmitted, super.key});

  /// Called after a successful submit — the screen uses this to pop
  /// back to the feed.
  final VoidCallback? onSubmitted;

  @override
  ConsumerState<PrayerWallPostForm> createState() => _PrayerWallPostFormState();
}

class _PrayerWallPostFormState extends ConsumerState<PrayerWallPostForm> {
  final TextEditingController _messageController = TextEditingController();
  bool _isAnonymous = false;
  String? _errorText;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String message = _messageController.text.trim();
    if (message.isEmpty) {
      setState(() => _errorText = 'Please write your prayer request.');
      return;
    }
    setState(() => _errorText = null);

    final notifier = ref.read(submitWallPostViewModelProvider.notifier);
    await notifier.submit(message: message, isAnonymous: _isAnonymous);

    if (!mounted) return;
    final state = ref.read(submitWallPostViewModelProvider);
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

    widget.onSubmitted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isSubmitting = ref.watch(
      submitWallPostViewModelProvider.select((state) => state.isLoading),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(
          label: 'Your prayer request',
          hint: "Share what's on your heart with the church...",
          controller: _messageController,
          maxLines: 5,
          errorText: _errorText,
          enabled: !isSubmitting,
        ),
        const SizedBox(height: AppSpacing.lg),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Post anonymously', style: textTheme.titleSmall),
          value: _isAnonymous,
          onChanged: isSubmitting
              ? null
              : (value) => setState(() => _isAnonymous = value),
        ),
        const SizedBox(height: AppSpacing.xxl),
        PremiumButton(
          label: 'Post to Wall',
          isLoading: isSubmitting,
          onPressed: isSubmitting ? null : _submit,
        ),
      ],
    );
  }
}
