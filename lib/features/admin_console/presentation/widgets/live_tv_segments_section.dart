import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_image_picker_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../../core/widgets/premium_youtube_field.dart';
import '../../../church_hub/domain/entities/live_tv_segment.dart';
import '../../../church_hub/presentation/providers/live_tv_segments_provider.dart';
import '../providers/live_tv_segment_provider.dart';

/// Replaces the old singleton `LiveStreamControlCard` — that flow had no
/// history, so ending a broadcast just erased it. This lists every past
/// segment (live one on top, archived ones newest-first, matching the
/// table's own sort) and starts new ones via "Go Live".
class LiveTvSegmentsSection extends ConsumerWidget {
  const LiveTvSegmentsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSegments = ref.watch(liveTvSegmentsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Live TV', style: Theme.of(context).textTheme.titleMedium),
            ),
            PremiumButton(
              label: 'Go Live',
              onPressed: () => _showGoLiveDialog(context, ref),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        asyncSegments.when(
          data: (segments) {
            if (segments.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Text('No broadcasts yet.'),
              );
            }
            return Column(
              children: [
                for (final segment in segments) ...[
                  _SegmentTile(segment: segment),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Text(
            "Couldn't load Live TV segments.",
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      ],
    );
  }

  Future<void> _showGoLiveDialog(BuildContext context, WidgetRef ref) async {
    await showDialog<void>(
      context: context,
      builder: (context) => const _GoLiveDialog(),
    );
  }
}

class _GoLiveDialog extends ConsumerStatefulWidget {
  const _GoLiveDialog();

  @override
  ConsumerState<_GoLiveDialog> createState() => _GoLiveDialogState();
}

class _GoLiveDialogState extends ConsumerState<_GoLiveDialog> {
  final _title = TextEditingController();
  final _thumbnailUrl = TextEditingController();
  final _youtubeVideoId = TextEditingController();
  final _streamUrl = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _thumbnailUrl.dispose();
    _youtubeVideoId.dispose();
    _streamUrl.dispose();
    super.dispose();
  }

  String? _orNull(TextEditingController controller) {
    final String value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _goLive() async {
    final notifier = ref.read(liveTvSegmentActionViewModelProvider.notifier);
    await notifier.goLive(
      title: _orNull(_title),
      thumbnailUrl: _orNull(_thumbnailUrl),
      youtubeVideoId: _orNull(_youtubeVideoId),
      streamUrl: _orNull(_streamUrl),
    );
    if (!mounted) return;
    final state = ref.read(liveTvSegmentActionViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      final String message = error is Failure
          ? failureMessage(error)
          : 'Something went wrong. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSaving = ref.watch(
      liveTvSegmentActionViewModelProvider.select((state) => state.isLoading),
    );

    return AlertDialog(
      title: const Text('Go Live'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Starting a new broadcast archives whichever one is currently live.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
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
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        PremiumButton(
          label: 'Go Live',
          isLoading: isSaving,
          onPressed: isSaving ? null : _goLive,
        ),
      ],
    );
  }
}

class _SegmentTile extends ConsumerWidget {
  const _SegmentTile({required this.segment});

  final LiveTvSegment segment;

  Future<void> _confirmArchive(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'End this broadcast?',
      message: 'It will move to the archive — its link stays saved for replay.',
    );
    if (confirmed) {
      await ref.read(liveTvSegmentActionViewModelProvider.notifier).archive(segment.id);
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this segment?',
      message: 'This removes it from the archive permanently.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref.read(liveTvSegmentActionViewModelProvider.notifier).delete(segment.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isBusy = ref.watch(
      liveTvSegmentActionViewModelProvider.select((state) => state.isLoading),
    );

    return PremiumCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (segment.isLive) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.error,
                          borderRadius: AppRadii.smRadius,
                        ),
                        child: Text(
                          'LIVE',
                          style: textTheme.labelSmall?.copyWith(color: scheme.onError),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    Flexible(
                      child: Text(
                        segment.title ?? 'Untitled broadcast',
                        style: textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  segment.isLive
                      ? 'Live now'
                      : segment.endedAt != null
                      ? 'Archived'
                      : 'Not started',
                  style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isBusy)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else ...[
            if (segment.isLive)
              IconButton(
                tooltip: 'End broadcast',
                icon: const Icon(Icons.stop_circle_outlined),
                onPressed: () => _confirmArchive(context, ref),
              ),
            IconButton(
              tooltip: 'Delete',
              icon: Icon(Icons.delete_outline, color: scheme.error),
              onPressed: () => _confirmDelete(context, ref),
            ),
          ],
        ],
      ),
    );
  }
}

/// Opens the "Go live from a link" dialog (YouTube video id or stream URL)
/// from anywhere, e.g. the desktop Live Stream tab.
Future<void> showGoLiveWithLinkDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (context) => const _GoLiveDialog());
