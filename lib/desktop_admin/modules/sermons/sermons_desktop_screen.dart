import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_colors.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/presentation/providers/admin_sermons_provider.dart';
import '../../../features/admin_console/presentation/providers/sermon_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/sermon_admin_form.dart';
import '../../../features/live_church/domain/entities/sermon.dart';
import '../../../features/live_church/presentation/providers/media_server_provider.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';
import '../../widgets/admin_status_chip.dart';
import '../dashboard/dashboard_desktop_screen.dart' show fullDate, shortDate;
import '../dashboard/dashboard_widgets.dart';

/// The message library: a count band on top, then every sermon and podcast
/// in one table. Reuses the mobile [SermonAdminForm] in a dialog.
class SermonsDesktopScreen extends ConsumerWidget {
  const SermonsDesktopScreen({super.key});

  Future<void> _openForm(BuildContext context, {Sermon? existingSermon}) {
    return showAdminFormDialog(
      context: context,
      title: existingSermon == null ? 'New sermon or podcast' : 'Edit sermon',
      width: 560,
      child: SermonAdminForm(
        existingSermon: existingSermon,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Sermon sermon) async {
    final datasource = ref.read(mediaServerRemoteDataSourceProvider);
    // The video and audio uploaded with it, on the church's media server.
    final Set<String> uploads = {
      for (final String? url in [sermon.videoUrl, sermon.audioUrl])
        if (datasource.mediaItemIdFromUrl(url) case final String id) id,
    };
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete "${sermon.title}"?',
      message: uploads.isEmpty
          ? 'Members can no longer watch or listen to it. This cannot be undone.'
          : 'Members can no longer watch or listen to it, and its uploaded '
                '${uploads.length == 1 ? 'file is' : 'files are'} deleted from the media server. '
                'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(sermonDeleteViewModelProvider(sermon.id).notifier).delete();
    if (ref.read(sermonDeleteViewModelProvider(sermon.id)).hasError) return;
    for (final String id in uploads) {
      try {
        await datasource.deleteMediaItem(id);
      } on Object {
        // Already gone, or the server is unreachable: the sermon is deleted
        // either way, and the file shows in the TV library to remove there.
      }
    }
    ref.invalidate(mediaServerItemsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSermons = ref.watch(adminSermonsProvider);
    final List<Sermon>? sermons = asyncSermons.value;
    final bool failed = asyncSermons.hasError && sermons == null;
    final DateTime now = DateTime.now();
    String? count(bool Function(Sermon) test) => sermons?.where(test).length.toString();
    final Sermon? latest = sermons == null || sermons.isEmpty
        ? null
        : sermons.reduce((a, b) => a.publishedAt.isAfter(b.publishedAt) ? a : b);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KpiStrip(
            items: [
              Kpi(label: 'In the library', value: sermons?.length.toString(), error: failed),
              Kpi(
                label: 'Added this month',
                value: count((s) => s.publishedAt.year == now.year && s.publishedAt.month == now.month),
                error: failed,
              ),
              Kpi(label: 'With video', value: count((s) => s.hasVideo), error: failed),
              Kpi(label: 'Audio only', value: count((s) => s.hasAudio && !s.hasVideo), error: failed),
              Kpi(
                label: 'Latest',
                value: sermons == null ? null : (latest == null ? 'None yet' : shortDate(latest.publishedAt.toLocal())),
                error: failed,
                comparison: latest?.title,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: asyncSermons.when(
              data: (sermons) => AdminDataTable<Sermon>(
                rows: [...sermons]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt)),
                rowId: (s) => s.id,
                searchableText: (s) => '${s.title} ${s.speaker ?? ''} ${s.series ?? ''} ${s.categoryName ?? ''}',
                searchHint: 'Search sermons',
                onRowTap: (s) => _openForm(context, existingSermon: s),
                emptyMessage: 'No sermons or podcasts yet. Add the first one and members see it in the app.',
                actions: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add sermon'),
                    onPressed: () => _openForm(context),
                  ),
                ],
                columns: [
                  DataTableColumnSpec<Sermon>(
                    label: 'Title',
                    comparator: (a, b) => a.title.compareTo(b.title),
                    cellBuilder: (s) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Thumb(url: s.thumbnailUrl, video: s.hasVideo),
                        const SizedBox(width: AppSpacing.md),
                        TitleCell(s.title, subtitle: s.series ?? s.categoryName),
                      ],
                    ),
                  ),
                  DataTableColumnSpec<Sermon>(
                    label: 'Speaker',
                    comparator: (a, b) => (a.speaker ?? '').compareTo(b.speaker ?? ''),
                    cellBuilder: (s) => Text(s.speaker ?? '—'),
                  ),
                  DataTableColumnSpec<Sermon>(
                    label: 'Published',
                    comparator: (a, b) => a.publishedAt.compareTo(b.publishedAt),
                    cellBuilder: (s) => Text(fullDate(s.publishedAt.toLocal())),
                  ),
                  DataTableColumnSpec<Sermon>(
                    label: 'Media',
                    cellBuilder: (s) => Wrap(
                      spacing: 6,
                      children: [
                        if (s.hasVideo)
                          StatusChip(
                            s.hasHostedVideo ? 'Video' : 'YouTube',
                            tone: ChipTone.accent,
                            icon: Icons.play_arrow_rounded,
                          ),
                        if (s.hasAudio) const StatusChip('Audio', icon: Icons.graphic_eq),
                        if (!s.hasVideo && !s.hasAudio) const StatusChip('No media', tone: ChipTone.warn),
                      ],
                    ),
                  ),
                  DataTableColumnSpec<Sermon>(
                    label: 'Views',
                    comparator: (a, b) => a.viewCount.compareTo(b.viewCount),
                    cellBuilder: (s) => NumberCell('${s.viewCount}', muted: s.viewCount == 0),
                  ),
                  DataTableColumnSpec<Sermon>(
                    label: 'Featured',
                    comparator: (a, b) => (a.isFeatured ? 1 : 0).compareTo(b.isFeatured ? 1 : 0),
                    cellBuilder: (s) => s.isFeatured
                        ? const StatusChip('Featured', tone: ChipTone.warn, icon: Icons.star_rounded)
                        : const SizedBox.shrink(),
                  ),
                  DataTableColumnSpec<Sermon>(
                    label: '',
                    cellBuilder: (s) => RowDeleteButton(onPressed: () => _delete(context, ref, s)),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Couldn't load sermons."),
                    TextButton(onPressed: () => ref.invalidate(adminSermonsProvider), child: const Text('Try again')),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A 16:9 thumbnail, or a tinted placeholder with the media type's icon.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.url, required this.video});

  final String? url;
  final bool video;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget placeholder = ColoredBox(
      color: Theme.of(context).brightness == Brightness.dark ? AppColors.railOliveDark : scheme.primaryContainer,
      child: Icon(video ? Icons.play_circle_outline : Icons.headphones_outlined, size: 18, color: scheme.primary),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: 64,
        height: 36,
        child: url == null || url!.isEmpty
            ? placeholder
            : Image.network(url!, fit: BoxFit.cover, errorBuilder: (context, error, stack) => placeholder),
      ),
    );
  }
}
