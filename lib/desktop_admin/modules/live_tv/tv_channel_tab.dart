import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/theming/app_colors.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../core/widgets/premium_toast.dart';
import '../../../features/live_church/domain/entities/tv_channel.dart';
import '../../../features/live_church/presentation/providers/media_server_provider.dart';
import '../../widgets/admin_form_dialog.dart';
import '../../widgets/media_item_actions.dart';
import '../../widgets/media_upload_status.dart';
import '../dashboard/broadcast_status.dart';
import '../dashboard/dashboard_desktop_screen.dart'
    show airingAt, mediaTitle, nextAiring, occurrencesBetween, relativeDay;

const List<String> _weekdays = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

const XTypeGroup _mediaTypes = XTypeGroup(
  label: 'video or audio',
  extensions: ['mp4', 'mov', 'm4v', 'mkv', 'webm', 'mp3', 'm4a', 'wav', 'aac'],
);

String _formatDuration(int? seconds) {
  if (seconds == null) return '—';
  final int h = seconds ~/ 3600;
  final String m = ((seconds % 3600) ~/ 60).toString().padLeft(h > 0 ? 2 : 1, '0');
  final String s = (seconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _format12h(int hour, int minute) {
  final int h = hour % 12 == 0 ? 12 : hour % 12;
  return '$h:${minute.toString().padLeft(2, '0')} ${hour < 12 ? 'AM' : 'PM'}';
}

String _typeLabel(String contentType) => switch (contentType) {
  'tv_filler' => 'Filler',
  'sermon' => 'Sermon',
  'message' => 'Message',
  _ => 'Programme',
};

String _errorMessage(Object error) {
  if (error is DioException) {
    final Object? data = error.response?.data;
    if (data is Map && data['error'] is String) return data['error'] as String;
    if (error.response?.statusCode == 401) {
      return "The media server refused this build's upload token.";
    }
    if (error.response == null) return "Couldn't reach the media server.";
  }
  return 'Something went wrong. Please try again.';
}

/// The 24/7 channel (`server/tv`): what's in the library, what's scheduled.
/// Filler loops whenever nothing is scheduled; a scheduled programme plays
/// from its start time until it ends or the next entry starts.
/// Whether a media item of [contentType] can be put on TV. Radio audio and
/// Academy (Bible Study) lessons stay out of the TV library.
bool showsInTvLibrary(String contentType) => !const {'radio_track', 'jingle', 'study'}.contains(contentType);

class TvChannelTab extends ConsumerStatefulWidget {
  const TvChannelTab({super.key});

  @override
  ConsumerState<TvChannelTab> createState() => _TvChannelTabState();
}

class _TvChannelTabState extends ConsumerState<TvChannelTab> {
  /// Several files can be picked; they upload one at a time, each library
  /// row showing where it stands.
  Future<void> _upload({required bool filler}) async {
    final List<XFile> picked = await openFiles(acceptedTypeGroups: [_mediaTypes]);
    if (picked.isEmpty || !mounted) return;
    startMediaUploads(context, ref, picked, contentType: filler ? 'tv_filler' : 'other');
  }

  Future<void> _delete(TvScheduleEntry entry) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Remove "${mediaTitle(entry.title)}" from the schedule?',
      message: 'The file stays in the library.',
      confirmLabel: 'Remove',
      isDestructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(mediaServerRemoteDataSourceProvider).deleteTvScheduleEntry(entry.id);
      ref.invalidate(tvScheduleProvider);
    } on Object catch (error) {
      if (mounted) showPremiumToast(context, _errorMessage(error));
    }
  }

  /// 0 = this week; the guide pages forward to see one-off airings.
  int _weekOffset = 0;

  Future<void> _schedule(List<MediaServerItem> library, {String? itemId}) {
    return showAdminFormDialog(
      context: context,
      title: 'Add to schedule',
      child: _ScheduleEntryForm(
        library: library,
        initialItemId: itemId,
        onSaved: () {
          ref.invalidate(tvScheduleProvider);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    if (!Env.isMediaServerConfigured) {
      return const Center(
        child: Text('The media server is not configured for this build (MEDIA_SERVER_BASE_URL).'),
      );
    }

    final asyncLibrary = ref.watch(mediaServerItemsProvider);
    final asyncSchedule = ref.watch(tvScheduleProvider);
    final List<MediaServerItem> library = (asyncLibrary.value ?? const [])
        .where((item) => showsInTvLibrary(item.contentType))
        .toList();
    final List<MediaServerItem> schedulable = library.where((item) => item.isReady).toList();
    refreshLibraryOnUploads(ref);
    final List<TvScheduleEntry> entries = asyncSchedule.value ?? const [];

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OnAirStrip(entries: entries, loading: asyncSchedule.isLoading),
          if (Env.mediaServerAdminToken.isEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'This build has no upload token (env/admin.json), so uploads and schedule changes will be refused.',
              style: text.bodyMedium?.copyWith(color: scheme.error),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Card(
                    title: 'Programme guide',
                    toolbar: [
                      IconButton(
                        tooltip: 'Previous week',
                        icon: const Icon(Icons.chevron_left),
                        onPressed: _weekOffset > 0 ? () => setState(() => _weekOffset--) : null,
                      ),
                      Text(_weekLabel(_weekOffset), style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                      IconButton(
                        tooltip: 'Next week',
                        icon: const Icon(Icons.chevron_right),
                        onPressed: _weekOffset < 8 ? () => setState(() => _weekOffset++) : null,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                        icon: const Icon(Icons.add),
                        label: const Text('Schedule a programme'),
                        onPressed: schedulable.isEmpty ? null : () => _schedule(schedulable),
                      ),
                    ],
                    child: asyncSchedule.when(
                      data: (entries) => _ProgrammeGuide(entries: entries, weekOffset: _weekOffset, onRemove: _delete),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Center(child: Text("Couldn't load the schedule. ${_errorMessage(error)}")),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                SizedBox(
                  width: 360,
                  child: _Card(
                    title: 'Library',
                    toolbar: [
                      IconButton(
                        tooltip: 'Refresh',
                        icon: const Icon(Icons.refresh),
                        onPressed: () => ref
                          ..invalidate(mediaServerItemsProvider)
                          ..invalidate(tvScheduleProvider),
                      ),
                      PopupMenuButton<bool>(
                        tooltip: 'Upload',
                        icon: const Icon(Icons.upload_outlined),
                        onSelected: (filler) => _upload(filler: filler),
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: false, child: Text('Upload a programme')),
                          PopupMenuItem(value: true, child: Text('Upload filler (loops between programmes)')),
                        ],
                      ),
                    ],
                    child: asyncLibrary.when(
                      data: (_) => _LibraryRail(
                        items: library,
                        onSchedule: (item) => _schedule(schedulable, itemId: item.id),
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Center(child: Text("Couldn't load the library. ${_errorMessage(error)}")),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _weekLabel(int offset) {
  final DateTime sunday = _weekStart(offset);
  final DateTime saturday = sunday.add(const Duration(days: 6));
  final String range = sunday.month == saturday.month
      ? '${sunday.day}–${saturday.day} ${_months[saturday.month - 1]}'
      : '${sunday.day} ${_months[sunday.month - 1]} – ${saturday.day} ${_months[saturday.month - 1]}';
  return offset == 0 ? 'This week, $range' : range;
}

/// The Sunday that starts the guide's week (the channel's week runs Sun–Sat).
DateTime _weekStart(int offset) {
  final DateTime today = DateUtils.dateOnly(DateTime.now());
  return today.subtract(Duration(days: today.weekday % 7)).add(Duration(days: 7 * offset));
}

String _hhmm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// A flat card: title row with its own toolbar, then the content.
class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child, this.toolbar = const []});

  final String title;
  final Widget child;
  final List<Widget> toolbar;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? scheme.surfaceContainer
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  ...toolbar,
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What's on the channel right now and what's next, on the brand's olive rail
/// colour: the channel's own broadcast strip.
class _OnAirStrip extends ConsumerWidget {
  const _OnAirStrip({required this.entries, required this.loading});

  final List<TvScheduleEntry> entries;
  final bool loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final Signal? channel = ref.watch(tvChannelSignalProvider).value;
    final DateTime now = DateTime.now();
    final onNow = airingAt(entries, now);
    final next = nextAiring(entries, now);
    const Color ink = AppColors.railInk;
    const Color muted = AppColors.railInkMuted;

    final String nowTitle = loading ? '…' : (onNow == null ? 'Filler loop' : mediaTitle(onNow.entry.title));
    double? progress;
    String nowTime = 'Plays until the next programme';
    if (onNow != null && (onNow.entry.durationSeconds ?? 0) > 0) {
      final int total = onNow.entry.durationSeconds!;
      final int done = now.difference(onNow.at).inSeconds;
      progress = (done / total).clamp(0, 1);
      final DateTime end = onNow.at.add(Duration(seconds: total));
      nowTime = '${_hhmm(onNow.at)} – ${_hhmm(end)}, ${((total - done) / 60).ceil()} min left';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppColors.railOliveDark : AppColors.railOlive,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _ChannelLamp(signal: channel),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Now on Awaken TV', style: text.bodySmall?.copyWith(color: muted)),
                const SizedBox(height: 2),
                Text(
                  nowTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge?.copyWith(color: ink, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (progress != null) ...[
                      SizedBox(
                        width: 160,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 4,
                            color: AppColors.railAccent,
                            backgroundColor: AppColors.railActive,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Flexible(
                      child: Text(
                        nowTime,
                        style: text.bodySmall?.copyWith(color: muted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(width: 1, height: 56, color: AppColors.railActive),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Up next', style: text.bodySmall?.copyWith(color: muted)),
                const SizedBox(height: 2),
                Text(
                  loading ? '…' : (next == null ? 'Nothing scheduled' : mediaTitle(next.entry.title)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium?.copyWith(color: ink, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  next == null
                      ? 'Filler keeps the channel on air'
                      : '${relativeDay(next.at, now)} at ${_hhmm(next.at)}',
                  style: text.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          if (Env.tvChannelHlsUrl != null)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                foregroundColor: ink,
                side: const BorderSide(color: AppColors.railInkMuted),
              ),
              icon: const Icon(Icons.link, size: 18),
              label: const Text('Copy channel link'),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: Env.tvChannelHlsUrl!));
                if (context.mounted) showPremiumToast(context, 'Channel link copied');
              },
            ),
        ],
      ),
    );
  }
}

class _ChannelLamp extends StatelessWidget {
  const _ChannelLamp({required this.signal});

  final Signal? signal;

  @override
  Widget build(BuildContext context) {
    final bool up = signal == Signal.up;
    final bool checking = signal == null;
    final Color c = up ? AppColors.statusUpDark : (checking ? AppColors.statusWaitDark : AppColors.onAirDark);
    final String label = up ? 'On air' : (checking ? 'Checking' : 'Off air');
    return SizedBox(
      width: 56,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c,
              boxShadow: up
                  ? [BoxShadow(color: c.withValues(alpha: 0.6), blurRadius: 10, offset: const Offset(0, 1))]
                  : null,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: c, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// The week as a TV guide: one row per day, a 24-hour timeline across, each
/// airing drawn as a block in its slot. Empty time plays filler. A red line
/// marks now on today's row.
class _ProgrammeGuide extends StatefulWidget {
  const _ProgrammeGuide({required this.entries, required this.weekOffset, required this.onRemove});

  final List<TvScheduleEntry> entries;
  final int weekOffset;
  final Future<void> Function(TvScheduleEntry) onRemove;

  @override
  State<_ProgrammeGuide> createState() => _ProgrammeGuideState();
}

class _ProgrammeGuideState extends State<_ProgrammeGuide> {
  static const double _hourW = 72;
  static const double _labelW = 92;
  static const double _rowH = 58;
  static const double _headerH = 28;
  final ScrollController _h = ScrollController();

  @override
  void initState() {
    super.initState();
    // Open on the current part of the day (an hour before now).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_h.hasClients) return;
      final double target = (DateTime.now().hour - 1).clamp(0, 23) * _hourW;
      _h.jumpTo(target.clamp(0, _h.position.maxScrollExtent));
    });
  }

  @override
  void dispose() {
    _h.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final DateTime sunday = _weekStart(widget.weekOffset);
    final DateTime now = DateTime.now();
    final List<DateTime> days = [for (int i = 0; i < 7; i++) sunday.add(Duration(days: i))];

    if (widget.entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.live_tv_outlined, size: 36, color: scheme.onSurfaceVariant),
            const SizedBox(height: AppSpacing.sm),
            Text('Nothing scheduled yet', style: text.titleMedium),
            const SizedBox(height: 4),
            Text(
              'The channel plays filler around the clock. Schedule a programme from the library.',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day labels stay put while the timeline scrolls sideways.
          SizedBox(
            width: _labelW,
            child: Column(
              children: [
                const SizedBox(height: _headerH),
                for (final d in days)
                  Container(
                    height: _rowH,
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: scheme.outlineVariant)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _weekdays[d.weekday % 7].substring(0, 3),
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: DateUtils.isSameDay(d, now) ? scheme.primary : null,
                          ),
                        ),
                        Text(
                          '${d.day} ${_months[d.month - 1]}',
                          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Scrollbar(
              controller: _h,
              child: SingleChildScrollView(
                controller: _h,
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 24 * _hourW,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: _headerH,
                        child: Stack(
                          children: [
                            for (int h = 0; h < 24; h++)
                              Positioned(
                                left: h * _hourW + 4,
                                top: 4,
                                child: Text(
                                  '${h.toString().padLeft(2, '0')}:00',
                                  style: text.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      for (final d in days) _dayRow(context, d, now),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayRow(BuildContext context, DateTime day, DateTime now) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final DateTime end = day.add(const Duration(days: 1));
    final bool today = DateUtils.isSameDay(day, now);
    final List<({TvScheduleEntry entry, DateTime at})> airings = [
      for (final e in widget.entries)
        for (final at in occurrencesBetween(e, day, end)) (entry: e, at: at),
    ];
    final Color onAir = Theme.of(context).brightness == Brightness.dark ? AppColors.onAirDark : AppColors.onAirLight;

    return Container(
      height: _rowH,
      decoration: BoxDecoration(
        color: today ? scheme.primaryContainer.withValues(alpha: 0.35) : null,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Stack(
        children: [
          for (int h = 1; h < 24; h++)
            Positioned(
              left: h * _hourW,
              top: 0,
              bottom: 0,
              child: Container(width: 1, color: scheme.outlineVariant.withValues(alpha: 0.5)),
            ),
          for (final a in airings) _block(context, a.entry, a.at, now),
          if (today)
            Positioned(
              left: (now.hour + now.minute / 60) * _hourW - 1,
              top: 0,
              bottom: 0,
              child: Container(width: 2, color: onAir),
            ),
        ],
      ),
    );
  }

  Widget _block(BuildContext context, TvScheduleEntry entry, DateTime at, DateTime now) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final int seconds = entry.durationSeconds ?? 1800;
    final double left = (at.hour + at.minute / 60) * _hourW;
    final double width = (seconds / 3600 * _hourW).clamp(6, 24 * _hourW - left).toDouble();
    final DateTime endAt = at.add(Duration(seconds: seconds));
    final bool airing = !now.isBefore(at) && now.isBefore(endAt);
    final bool once = entry.airDate != null;
    final Color fill = airing ? scheme.primary : (once ? scheme.secondaryContainer : scheme.primaryContainer);
    final Color ink = airing ? scheme.onPrimary : (once ? scheme.onSecondaryContainer : scheme.onPrimaryContainer);
    final String when = once ? 'Once, ${entry.airDate}' : 'Every ${_weekdays[entry.dayOfWeek!]}';

    return Positioned(
      left: left + 1,
      top: 6,
      bottom: 6,
      width: width - 2,
      child: Tooltip(
        message: '${mediaTitle(entry.title)}\n${_hhmm(at)} – ${_hhmm(endAt)}, $when',
        child: Material(
          color: fill,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => _showEntry(context, entry, at, endAt, when),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: width < 56
                  ? const SizedBox.shrink()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          mediaTitle(entry.title),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium?.copyWith(color: ink, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          _hhmm(at),
                          maxLines: 1,
                          style: text.labelSmall?.copyWith(color: ink.withValues(alpha: 0.8)),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showEntry(BuildContext context, TvScheduleEntry entry, DateTime at, DateTime endAt, String when) async {
    final bool? remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(mediaTitle(entry.title)),
        content: Text('${_hhmm(at)} – ${_hhmm(endAt)} (${_formatDuration(entry.durationSeconds)})\n$when'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Remove from schedule', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Close'),
          ),
        ],
      ),
    );
    if (remove ?? false) await widget.onRemove(entry);
  }
}

/// The library as a rail: search, then each file with its status and a
/// Schedule action once it's ready.
class _LibraryRail extends StatefulWidget {
  const _LibraryRail({required this.items, required this.onSchedule});

  final List<MediaServerItem> items;
  final void Function(MediaServerItem) onSchedule;

  @override
  State<_LibraryRail> createState() => _LibraryRailState();
}

class _LibraryRailState extends State<_LibraryRail> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    int rank(MediaServerItem i) => i.status == 'failed' ? 0 : (i.isReady ? (i.isFiller ? 3 : 2) : 1);
    final List<MediaServerItem> shown =
        widget.items.where((i) => _query.isEmpty || i.title.toLowerCase().contains(_query.toLowerCase())).toList()
          // Problems first, then work in progress, programmes, filler.
          ..sort((a, b) => rank(a).compareTo(rank(b)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: const InputDecoration(
            isDense: true,
            prefixIcon: Icon(Icons.search, size: 20),
            hintText: 'Search the library',
          ),
          onChanged: (q) => setState(() => _query = q),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: shown.isEmpty
              ? Center(
                  child: Text(
                    widget.items.isEmpty ? 'No files yet. Use the upload button above.' : 'Nothing matches "$_query".',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                )
              : ListView.separated(
                  itemCount: shown.length,
                  separatorBuilder: (context, index) => Divider(height: 1, color: scheme.outlineVariant),
                  itemBuilder: (context, i) => _LibraryCell(item: shown[i], onSchedule: widget.onSchedule),
                ),
        ),
      ],
    );
  }
}

class _LibraryCell extends ConsumerWidget {
  const _LibraryCell({required this.item, required this.onSchedule});

  final MediaServerItem item;
  final void Function(MediaServerItem) onSchedule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final MediaUpload? upload = ref.watch(mediaUploadsProvider.select((u) => u[item.id]));
    final Color waiting = dark ? AppColors.statusWaitDark : AppColors.statusWaitLight;
    final (String status, Color color) = switch ((item.status, upload?.phase)) {
      ('ready', null) => ('Ready', dark ? AppColors.statusUpDark : AppColors.statusUpLight),
      (_, MediaUploadPhase.paused) => ('Paused', scheme.error),
      (_, MediaUploadPhase.waiting) => ('Waiting', waiting),
      (_, MediaUploadPhase.compressing) => ('Compressing', waiting),
      (_, MediaUploadPhase.sending) => ('Uploading', waiting),
      ('failed', _) => ('Failed', scheme.error),
      ('processing', _) => ('Unfinished', scheme.error),
      _ => ('Processing', waiting),
    };
    final String? uploadLine = item.isReady && upload == null ? null : mediaUploadLine(item, upload);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(item.isFiller ? Icons.loop : Icons.movie_outlined, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mediaTitle(item.title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        status,
                        style: text.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${_typeLabel(item.contentType)}${item.durationSeconds == null ? '' : ', ${_formatDuration(item.durationSeconds)}'}',
                        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (uploadLine != null)
                  Text(
                    upload == null ? '$uploadLine. Upload the same file again, or delete it.' : uploadLine,
                    style: text.bodySmall?.copyWith(color: upload == null ? scheme.error : scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          if (upload?.phase == MediaUploadPhase.paused) ResumeUploadButton(upload: upload!),
          if (item.isReady) TextButton(onPressed: () => onSchedule(item), child: const Text('Schedule')),
          MediaItemActions(item: item),
        ],
      ),
    );
  }
}

class _ScheduleEntryForm extends ConsumerStatefulWidget {
  const _ScheduleEntryForm({required this.library, required this.onSaved, this.initialItemId});

  final List<MediaServerItem> library;
  final String? initialItemId;
  final VoidCallback onSaved;

  @override
  ConsumerState<_ScheduleEntryForm> createState() => _ScheduleEntryFormState();
}

class _ScheduleEntryFormState extends ConsumerState<_ScheduleEntryForm> {
  late String _mediaItemId = widget.initialItemId ?? widget.library.first.id;
  bool _weekly = true;
  int _dayOfWeek = DateTime.now().weekday % 7;
  DateTime _airDate = DateTime.now();
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  bool _saving = false;
  String? _error;

  String get _timeText => '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

  String get _dateText =>
      '${_airDate.year}-${_airDate.month.toString().padLeft(2, '0')}-${_airDate.day.toString().padLeft(2, '0')}';

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _time,
      // An explicit AM/PM toggle: the 24-hour dial made 9:14 vs 21:14 easy to mix up.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _time = picked);
  }

  /// Quick test entry: once, today, five minutes from now.
  void _fiveMinutesFromNow() {
    final DateTime at = DateTime.now().add(const Duration(minutes: 5));
    setState(() {
      _weekly = false;
      _airDate = at;
      _time = TimeOfDay(hour: at.hour, minute: at.minute);
    });
  }

  Future<void> _pickDate() async {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _airDate.isBefore(today) ? today : _airDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _airDate = picked);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(mediaServerRemoteDataSourceProvider)
          .createTvScheduleEntry(
            mediaItemId: _mediaItemId,
            startTime: _timeText,
            dayOfWeek: _weekly ? _dayOfWeek : null,
            airDate: _weekly ? null : _dateText,
          );
      widget.onSaved();
    } on Object catch (error) {
      if (mounted) setState(() => _error = _errorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          // Without this the button sizes to its longest title and overflows the dialog.
          isExpanded: true,
          initialValue: _mediaItemId,
          decoration: const InputDecoration(
            labelText: 'Programme',
            helperText: 'Only finished uploads can be scheduled.',
          ),
          items: [
            for (final item in widget.library)
              DropdownMenuItem(
                value: item.id,
                child: Text(
                  '${mediaTitle(item.title)}  ·  ${_typeLabel(item.contentType)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (id) => setState(() => _mediaItemId = id!),
        ),
        const SizedBox(height: AppSpacing.md),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('Every week')),
            ButtonSegment(value: false, label: Text('Once')),
          ],
          selected: {_weekly},
          onSelectionChanged: (s) => setState(() => _weekly = s.first),
        ),
        const SizedBox(height: AppSpacing.md),
        if (_weekly)
          DropdownButtonFormField<int>(
            initialValue: _dayOfWeek,
            decoration: const InputDecoration(labelText: 'Day'),
            items: [
              for (int i = 0; i < 7; i++) DropdownMenuItem(value: i, child: Text(_weekdays[i])),
            ],
            onChanged: (d) => setState(() => _dayOfWeek = d!),
          )
        else
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text('Date: $_dateText'),
            onPressed: _pickDate,
          ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          icon: const Icon(Icons.schedule),
          label: Text('Starts at ${_format12h(_time.hour, _time.minute)} (church local time)'),
          onPressed: _pickTime,
        ),
        const SizedBox(height: AppSpacing.xs),
        TextButton(
          onPressed: _fiveMinutesFromNow,
          child: const Text('Once, 5 minutes from now (for a quick test)'),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(_error!, style: TextStyle(color: scheme.error)),
        ],
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Add to schedule'),
        ),
      ],
    );
  }
}
