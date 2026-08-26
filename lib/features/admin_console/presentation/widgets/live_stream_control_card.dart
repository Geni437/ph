import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_image_picker_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../../core/widgets/premium_youtube_field.dart';
import '../../../church_hub/domain/entities/live_stream_status.dart';
import '../providers/live_stream_status_form_view_model.dart';

/// Embedded directly in the hub screen rather than a separate route —
/// `live_stream_status` is a singleton row, so there's no "list of live
/// streams" to navigate between, just one control surface to flip live
/// on/off and set what's currently playing.
class LiveStreamControlCard extends ConsumerStatefulWidget {
  const LiveStreamControlCard({required this.status, super.key});

  final LiveStreamStatus status;

  @override
  ConsumerState<LiveStreamControlCard> createState() =>
      _LiveStreamControlCardState();
}

class _LiveStreamControlCardState extends ConsumerState<LiveStreamControlCard> {
  late final TextEditingController _title = TextEditingController(
    text: widget.status.title ?? '',
  );
  late final TextEditingController _thumbnailUrl = TextEditingController(
    text: widget.status.thumbnailUrl ?? '',
  );
  late final TextEditingController _youtubeVideoId = TextEditingController(
    text: widget.status.youtubeVideoId ?? '',
  );
  late final TextEditingController _streamUrl = TextEditingController(
    text: widget.status.streamUrl ?? '',
  );
  late bool _isLive = widget.status.isLive;

  @override
  void dispose() {
    _title.dispose();
    _thumbnailUrl.dispose();
    _youtubeVideoId.dispose();
    _streamUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final notifier = ref.read(liveStreamStatusFormViewModelProvider.notifier);
    await notifier.save({
      'is_live': _isLive,
      'title': _title.text.trim().isEmpty ? null : _title.text.trim(),
      'thumbnail_url': _thumbnailUrl.text.trim().isEmpty
          ? null
          : _thumbnailUrl.text.trim(),
      'youtube_video_id': _youtubeVideoId.text.trim().isEmpty
          ? null
          : _youtubeVideoId.text.trim(),
      'stream_url': _streamUrl.text.trim().isEmpty ? null : _streamUrl.text.trim(),
    });

    if (!mounted) return;
    final state = ref.read(liveStreamStatusFormViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      final String failureText = error is Failure
          ? failureMessage(error)
          : 'Something went wrong. Please try again.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failureText)));
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Live stream status saved.')));
  }

  @override
  Widget build(BuildContext context) {
    final bool isSaving = ref.watch(
      liveStreamStatusFormViewModelProvider.select((state) => state.isLoading),
    );

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Live Stream', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Currently live'),
            value: _isLive,
            onChanged: (value) => setState(() => _isLive = value),
          ),
          const SizedBox(height: AppSpacing.md),
          PremiumTextField(label: 'Title (optional)', controller: _title),
          const SizedBox(height: AppSpacing.lg),
          PremiumImagePickerField(
            label: 'Thumbnail (optional)',
            controller: _thumbnailUrl,
            storageFolder: 'live-stream',
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumYoutubeField(
            label: 'YouTube Video (optional)',
            controller: _youtubeVideoId,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'Direct Stream URL (optional, HLS .m3u8)',
            controller: _streamUrl,
            hint: 'e.g. https://example.com/live/stream.m3u8',
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'If set, this takes priority over the YouTube video above — '
            'use this for a real TV channel/network stream instead of a '
            'single YouTube video.',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumButton(
            label: 'Save',
            isLoading: isSaving,
            onPressed: isSaving ? null : _save,
          ),
        ],
      ),
    );
  }
}
