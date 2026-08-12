import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/download_state.dart';
import '../../domain/entities/sermon.dart';
import '../providers/downloads_view_model.dart';

/// Reflects `DownloadsViewModel`'s three states for one sermon: not
/// downloaded (tap to start), downloading (progress ring), downloaded (tap
/// to remove). Never shown for a sermon without audio — video is
/// streamed-only, never downloaded.
class DownloadButton extends ConsumerWidget {
  const DownloadButton({required this.sermon, super.key});

  final Sermon sermon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!sermon.hasAudio) return const SizedBox.shrink();

    final asyncState = ref.watch(downloadsViewModelProvider(sermon.id));
    final notifier = ref.read(downloadsViewModelProvider(sermon.id).notifier);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return asyncState.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(10),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (error, stackTrace) => IconButton(
        tooltip: 'Retry download',
        icon: Icon(Icons.error_outline, color: scheme.error),
        onPressed: () => notifier.download(sermon),
      ),
      data: (downloadState) => switch (downloadState) {
        DownloadStateNotDownloaded() => IconButton(
          tooltip: 'Download for offline listening',
          icon: const Icon(Icons.download_outlined),
          onPressed: () => notifier.download(sermon),
        ),
        DownloadStateDownloading(:final progress) => Semantics(
          label: 'Downloading, ${(progress * 100).round()} percent',
          child: SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(strokeWidth: 2, value: progress),
                Icon(
                  Icons.download_outlined,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        DownloadStateDownloaded() => IconButton(
          tooltip: 'Remove download',
          icon: Icon(Icons.download_done, color: scheme.primary),
          onPressed: notifier.remove,
        ),
      },
    );
  }
}
