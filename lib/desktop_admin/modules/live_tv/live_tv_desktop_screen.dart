import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/admin_routes.dart';
import '../../../core/theming/app_colors.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/presentation/providers/admin_live_stream_provider.dart';
import '../../../features/admin_console/presentation/providers/live_tv_segment_provider.dart';
import '../../../features/admin_console/presentation/providers/service_time_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/live_tv_segments_section.dart';
import '../../../features/admin_console/presentation/widgets/service_time_admin_form.dart';
import '../../../features/church_hub/domain/entities/live_tv_segment.dart';
import '../../../features/church_hub/domain/entities/service_time.dart';
import '../../../features/church_hub/presentation/providers/live_tv_segments_provider.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';
import '../dashboard/broadcast_status.dart';
import '../dashboard/dashboard_desktop_screen.dart' show hhmm, nextServiceAfter, relativeDay, shortDate;
import 'tv_channel_tab.dart';

const List<String> _weekdayLabels = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
];

/// Live TV's 2 concerns as 2 tabs: the live broadcast history/control, and
/// the general Service Times list — each reusing its exact mobile
/// form/provider.
class LiveTvDesktopScreen extends StatelessWidget {
  const LiveTvDesktopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Live Stream'),
              Tab(text: '24/7 Channel'),
              Tab(text: 'Service Times'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _LiveStreamTab(),
                TvChannelTab(),
                _ServiceTimesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Live Stream: is the church live right now, how to go live, and the
/// broadcast history. The Studio is the main way to produce a service; a
/// link (YouTube or a stream URL) is the fallback.
class _LiveStreamTab extends ConsumerWidget {
  const _LiveStreamTab();

  Future<void> _end(BuildContext context, WidgetRef ref, LiveTvSegment segment) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'End the live service?',
      message: 'Members stop seeing it as live and it moves to past broadcasts. '
          'If the Studio is still streaming, stop it there too.',
      confirmLabel: 'End live service',
      isDestructive: true,
    );
    if (confirmed) await ref.read(liveTvSegmentActionViewModelProvider.notifier).archive(segment.id);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, LiveTvSegment segment) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this broadcast?',
      message: 'It disappears from past broadcasts. This cannot be undone.',
      isDestructive: true,
    );
    if (confirmed) await ref.read(liveTvSegmentActionViewModelProvider.notifier).delete(segment.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSegments = ref.watch(liveTvSegmentsProvider);
    final LiveSignal? live = ref.watch(liveSignalProvider).value;
    final List<ServiceTime> services = ref.watch(adminServiceTimesProvider).value ?? const [];
    final TextTheme text = Theme.of(context).textTheme;
    final List<LiveTvSegment> segments = asyncSegments.value ?? const [];
    final LiveTvSegment? current = segments.where((s) => s.isLive).firstOrNull;
    final List<LiveTvSegment> past = segments.where((s) => !s.isLive).toList()
      ..sort((a, b) => (b.startedAt ?? DateTime(0)).compareTo(a.startedAt ?? DateTime(0)));
    final next = nextServiceAfter(services, DateTime.now());

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LiveHero(
            current: current,
            stale: live?.stale ?? false,
            streaming: live?.signal == Signal.up,
            nextService: next == null ? null : '${next.service.label}, ${relativeDay(next.at, DateTime.now())} at ${hhmm(next.at)}',
            onOpenStudio: () => context.go(AdminRoutes.studio),
            onLink: () => showGoLiveWithLinkDialog(context),
            onEnd: current == null ? null : () => _end(context, ref, current),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Past broadcasts', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: asyncSegments.when(
              data: (_) => AdminDataTable<LiveTvSegment>(
                rows: past,
                rowId: (s) => s.id,
                searchableText: (s) => s.title ?? '',
                searchHint: 'Search broadcasts',
                emptyMessage: 'No past broadcasts yet. Services you stream appear here.',
                columns: [
                  DataTableColumnSpec<LiveTvSegment>(
                    label: 'Broadcast',
                    comparator: (a, b) => (a.title ?? '').compareTo(b.title ?? ''),
                    cellBuilder: (s) => Text(s.title ?? 'Live service', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  DataTableColumnSpec<LiveTvSegment>(
                    label: 'Started',
                    comparator: (a, b) => (a.startedAt ?? DateTime(0)).compareTo(b.startedAt ?? DateTime(0)),
                    cellBuilder: (s) => Text(
                      s.startedAt == null ? '—' : '${shortDate(s.startedAt!.toLocal())}, ${hhmm(s.startedAt!.toLocal())}',
                    ),
                  ),
                  DataTableColumnSpec<LiveTvSegment>(
                    label: 'Length',
                    cellBuilder: (s) {
                      if (s.startedAt == null || s.endedAt == null) return const Text('—');
                      final Duration d = s.endedAt!.difference(s.startedAt!);
                      return Text(d.inHours > 0 ? '${d.inHours} h ${d.inMinutes % 60} min' : '${d.inMinutes} min');
                    },
                  ),
                  DataTableColumnSpec<LiveTvSegment>(
                    label: 'Source',
                    cellBuilder: (s) => Text(
                      (s.streamUrl ?? '').isNotEmpty
                          ? 'Studio'
                          : (s.youtubeVideoId ?? '').isNotEmpty
                              ? 'YouTube'
                              : '—',
                    ),
                  ),
                  DataTableColumnSpec<LiveTvSegment>(
                    label: '',
                    cellBuilder: (s) => IconButton(
                      tooltip: 'Delete',
                      icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                      onPressed: () => _delete(context, ref, s),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => const Center(child: Text("Couldn't load broadcasts.")),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveHero extends StatelessWidget {
  const _LiveHero({
    required this.current,
    required this.stale,
    required this.streaming,
    required this.nextService,
    required this.onOpenStudio,
    required this.onLink,
    required this.onEnd,
  });

  final LiveTvSegment? current;
  final bool stale;
  final bool streaming;
  final String? nextService;
  final VoidCallback onOpenStudio;
  final VoidCallback onLink;
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final bool onAir = current != null && streaming;
    final bool warn = current != null && stale;
    final Color lamp = onAir ? AppColors.onAirDark : (warn ? AppColors.statusWaitDark : AppColors.railInkMuted);
    final String state = onAir ? 'ON AIR' : (warn ? 'NOT STREAMING' : 'OFF AIR');
    final String headline = current == null ? 'No live service right now' : (current!.title ?? 'Live service');
    final String detail = onAir
        ? 'Live since ${hhmm(current!.startedAt?.toLocal() ?? DateTime.now())}. Members see it on Watch Live.'
        : warn
            ? 'Marked live, but no stream is arriving. Start the Studio or end this service.'
            : (nextService == null ? 'No service times are set.' : 'Next service: $nextService');

    ButtonStyle light({bool filled = false}) => (filled ? FilledButton.styleFrom : OutlinedButton.styleFrom)(
          minimumSize: const Size(0, 44),
          backgroundColor: filled ? AppColors.railAccent : null,
          foregroundColor: filled ? AppColors.railOlive : AppColors.railInk,
          side: filled ? null : const BorderSide(color: AppColors.railInkMuted),
        );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: dark ? AppColors.railOliveDark : AppColors.railOlive,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: onAir ? AppColors.onAirLight : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: lamp, width: 1.5),
            ),
            child: Row(
              children: [
                Icon(Icons.circle, size: 10, color: onAir ? Colors.white : lamp),
                const SizedBox(width: 8),
                Text(state, style: text.labelLarge?.copyWith(color: onAir ? Colors.white : lamp, fontWeight: FontWeight.w800, letterSpacing: 1)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(headline, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleLarge?.copyWith(color: AppColors.railInk, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(detail, style: text.bodyMedium?.copyWith(color: warn ? AppColors.statusWaitDark : AppColors.railInkMuted)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          if (current != null) ...[
            OutlinedButton.icon(style: light(), icon: const Icon(Icons.videocam_outlined), label: const Text('Open Studio'), onPressed: onOpenStudio),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: AppColors.onAirLight, foregroundColor: Colors.white),
              icon: const Icon(Icons.stop_circle_outlined),
              label: const Text('End live service'),
              onPressed: onEnd,
            ),
          ] else ...[
            OutlinedButton.icon(style: light(), icon: const Icon(Icons.link), label: const Text('Go live with a link'), onPressed: onLink),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.icon(style: light(filled: true), icon: const Icon(Icons.videocam_outlined), label: const Text('Produce in the Studio'), onPressed: onOpenStudio),
          ],
        ],
      ),
    );
  }
}

class _ServiceTimesTab extends ConsumerWidget {
  const _ServiceTimesTab();

  Future<void> _openForm(
    BuildContext context, {
    ServiceTime? existingServiceTime,
  }) {
    return showAdminFormDialog(
      context: context,
      title: existingServiceTime == null
          ? 'New Service Time'
          : 'Edit Service Time',
      child: ServiceTimeAdminForm(
        existingServiceTime: existingServiceTime,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this service time?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(serviceTimeDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTimes = ref.watch(adminServiceTimesProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              icon: const Icon(Icons.add),
              label: const Text('Add service time'),
              onPressed: () => _openForm(context),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncTimes.when(
              data: (times) => AdminDataTable<ServiceTime>(
                rows: times,
                rowId: (t) => t.id,
                onRowTap: (t) => _openForm(context, existingServiceTime: t),
                emptyMessage: 'No service times yet.',
                columns: [
                  DataTableColumnSpec<ServiceTime>(
                    label: 'Day',
                    comparator: (a, b) => a.dayOfWeek.compareTo(b.dayOfWeek),
                    cellBuilder: (t) => Text(_weekdayLabels[t.dayOfWeek]),
                  ),
                  DataTableColumnSpec<ServiceTime>(
                    label: 'Time',
                    comparator: (a, b) => a.startTime.compareTo(b.startTime),
                    cellBuilder: (t) => Text(t.startTime),
                  ),
                  DataTableColumnSpec<ServiceTime>(
                    label: 'Label',
                    comparator: (a, b) => a.label.compareTo(b.label),
                    cellBuilder: (t) => Text(t.label),
                  ),
                  DataTableColumnSpec<ServiceTime>(
                    label: 'Location',
                    comparator: (a, b) =>
                        (a.location ?? '').compareTo(b.location ?? ''),
                    cellBuilder: (t) => Text(t.location ?? '—'),
                  ),
                  DataTableColumnSpec<ServiceTime>(
                    label: '',
                    cellBuilder: (t) => IconButton(
                      tooltip: 'Delete',
                      icon: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () => _delete(context, ref, t.id),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  const Center(child: Text("Couldn't load service times.")),
            ),
          ),
        ],
      ),
    );
  }
}
