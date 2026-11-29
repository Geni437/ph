import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../core/widgets/premium_toast.dart';
import '../../../features/live_church/domain/entities/tv_channel.dart';
import '../../../features/live_church/presentation/providers/media_server_provider.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';

const List<String> _weekdays = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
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
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _format12h(int hour, int minute) {
  final int h = hour % 12 == 0 ? 12 : hour % 12;
  return '$h:${minute.toString().padLeft(2, '0')} ${hour < 12 ? 'AM' : 'PM'}';
}

/// When [entry] next airs, by this computer's clock (which should be on church
/// time). Makes a wrong day or AM/PM obvious right after saving.
String _nextAiring(TvScheduleEntry entry) {
  final DateTime now = DateTime.now();
  final int hour = int.parse(entry.startTime.substring(0, 2));
  final int minute = int.parse(entry.startTime.substring(3, 5));
  DateTime at;
  if (entry.airDate != null) {
    final DateTime d = DateTime.parse(entry.airDate!);
    at = DateTime(d.year, d.month, d.day, hour, minute);
    if (at.isBefore(now)) return 'Already aired';
  } else {
    at = DateTime(now.year, now.month, now.day, hour, minute);
    // DateTime.weekday is Mon=1..Sun=7; dayOfWeek is Sun=0..Sat=6.
    while (at.weekday % 7 != entry.dayOfWeek || !at.isAfter(now)) {
      at = at.add(const Duration(days: 1));
    }
  }
  final bool today = DateUtils.isSameDay(at, now);
  final String day = today ? 'Today' : '${_weekdays[at.weekday % 7].substring(0, 3)} ${at.day} ${_months[at.month - 1]}';
  return '$day, ${_format12h(hour, minute)}';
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
class TvChannelTab extends ConsumerStatefulWidget {
  const TvChannelTab({super.key});

  @override
  ConsumerState<TvChannelTab> createState() => _TvChannelTabState();
}

class _TvChannelTabState extends ConsumerState<TvChannelTab> {
  String? _uploadingTitle;
  double _progress = 0;

  Future<void> _upload({required bool filler}) async {
    final XFile? picked = await openFile(acceptedTypeGroups: [_mediaTypes]);
    if (picked == null) return;
    final String title = picked.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
    setState(() {
      _uploadingTitle = title;
      _progress = 0;
    });
    try {
      final datasource = ref.read(mediaServerRemoteDataSourceProvider);
      await datasource.uploadMedia(
        file: picked,
        title: title,
        contentType: filler ? 'tv_filler' : 'other',
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      ref.invalidate(mediaServerItemsProvider);
      if (mounted) showPremiumToast(context, 'Uploaded "$title"');
    } on Object catch (error) {
      if (mounted) {
        showPremiumToast(context, '${_errorMessage(error)} Upload the same file again to resume.');
      }
    } finally {
      if (mounted) setState(() => _uploadingTitle = null);
    }
  }

  Future<void> _addToSchedule(List<MediaServerItem> library) {
    return showAdminFormDialog(
      context: context,
      title: 'Add to schedule',
      child: _ScheduleEntryForm(
        library: library,
        onSaved: () {
          ref.invalidate(tvScheduleProvider);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  Future<void> _delete(TvScheduleEntry entry) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Remove "${entry.title}" from the schedule?',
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
        .where((item) => item.contentType != 'radio_track')
        .toList();
    final List<MediaServerItem> schedulable = library.where((item) => item.isReady).toList();
    final bool busy = _uploadingTitle != null;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Awaken TV · 24/7', style: text.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    SelectableText(
                      Env.tvChannelHlsUrl ?? 'Channel address not configured (MEDIA_LIVE_BASE_URL).',
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  IconButton(
                    tooltip: 'Refresh',
                    icon: const Icon(Icons.refresh),
                    onPressed: () => ref
                      ..invalidate(mediaServerItemsProvider)
                      ..invalidate(tvScheduleProvider),
                  ),
                  // The app theme's buttons are full-width; inside a Wrap that
                  // is infinite and blanked the whole tab, so size to content.
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                    icon: const Icon(Icons.loop),
                    label: const Text('Upload filler'),
                    onPressed: busy ? null : () => _upload(filler: true),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                    icon: const Icon(Icons.upload_file_outlined),
                    label: const Text('Upload programme'),
                    onPressed: busy ? null : () => _upload(filler: false),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                    icon: const Icon(Icons.add),
                    label: const Text('Add to schedule'),
                    onPressed: schedulable.isEmpty ? null : () => _addToSchedule(schedulable),
                  ),
                ],
              ),
            ],
          ),
          if (Env.mediaServerAdminToken.isEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'This build has no upload token (env/admin.json), so uploads and schedule changes will be refused.',
              style: text.bodyMedium?.copyWith(color: scheme.error),
            ),
          ],
          if (busy) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Uploading "$_uploadingTitle"… ${(_progress * 100).round()}%', style: text.bodyMedium),
            const SizedBox(height: AppSpacing.xs),
            LinearProgressIndicator(value: _progress),
          ],
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _Panel(
                    title: 'Schedule',
                    subtitle: "Times are the church's local time. Filler plays whenever nothing is scheduled.",
                    child: asyncSchedule.when(
                      data: (entries) => AdminDataTable<TvScheduleEntry>(
                        rows: entries,
                        rowId: (e) => e.id,
                        emptyMessage: 'Nothing scheduled. The channel is showing filler, or "Off air" if there is none.',
                        columns: [
                          DataTableColumnSpec<TvScheduleEntry>(
                            label: 'When',
                            cellBuilder: (e) => Text(
                              e.airDate != null ? 'Once, ${e.airDate}' : 'Every ${_weekdays[e.dayOfWeek!]}',
                            ),
                          ),
                          DataTableColumnSpec<TvScheduleEntry>(
                            label: 'Starts',
                            comparator: (a, b) => a.startTime.compareTo(b.startTime),
                            cellBuilder: (e) => Text(_format12h(
                              int.parse(e.startTime.substring(0, 2)),
                              int.parse(e.startTime.substring(3, 5)),
                            )),
                          ),
                          DataTableColumnSpec<TvScheduleEntry>(
                            label: 'Next airing',
                            cellBuilder: (e) => Text(_nextAiring(e)),
                          ),
                          DataTableColumnSpec<TvScheduleEntry>(
                            label: 'Programme',
                            comparator: (a, b) => a.title.compareTo(b.title),
                            cellBuilder: (e) => Text(e.title),
                          ),
                          DataTableColumnSpec<TvScheduleEntry>(
                            label: 'Length',
                            cellBuilder: (e) => Text(_formatDuration(e.durationSeconds)),
                          ),
                          DataTableColumnSpec<TvScheduleEntry>(
                            label: '',
                            cellBuilder: (e) => IconButton(
                              tooltip: 'Remove from schedule',
                              icon: Icon(Icons.delete_outline, color: scheme.error),
                              onPressed: () => _delete(e),
                            ),
                          ),
                        ],
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Center(child: Text("Couldn't load the schedule. ${_errorMessage(error)}")),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xl),
                Expanded(
                  flex: 2,
                  child: _Panel(
                    title: 'Library',
                    subtitle: 'A file can be scheduled once it shows Ready.',
                    child: asyncLibrary.when(
                      data: (_) => AdminDataTable<MediaServerItem>(
                        rows: library,
                        rowId: (i) => i.id,
                        searchableText: (i) => i.title,
                        emptyMessage: 'No files yet. Upload filler or a programme.',
                        // One column on purpose: in this narrow panel, extra
                        // columns were cut off, hiding that uploads hadn't finished.
                        columns: [
                          DataTableColumnSpec<MediaServerItem>(
                            label: 'File',
                            comparator: (a, b) => a.title.compareTo(b.title),
                            cellBuilder: (i) => _LibraryCell(item: i),
                          ),
                        ],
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

class _LibraryCell extends StatelessWidget {
  const _LibraryCell({required this.item});

  final MediaServerItem item;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final (String status, Color color) = switch (item.status) {
      'ready' => ('Ready', scheme.primary),
      'failed' => ('Failed, upload it again', scheme.error),
      _ => ('Still uploading', scheme.tertiary),
    };
    final String length = item.durationSeconds == null ? '' : '  ·  ${_formatDuration(item.durationSeconds)}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(item.title, overflow: TextOverflow.ellipsis),
          Text.rich(
            TextSpan(
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              children: [
                TextSpan(text: '${_typeLabel(item.contentType)}$length  ·  '),
                TextSpan(text: status, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.subtitle, required this.child});

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleSmall),
        Text(subtitle, style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: AppSpacing.sm),
        Expanded(child: child),
      ],
    );
  }
}

class _ScheduleEntryForm extends ConsumerStatefulWidget {
  const _ScheduleEntryForm({required this.library, required this.onSaved});

  final List<MediaServerItem> library;
  final VoidCallback onSaved;

  @override
  ConsumerState<_ScheduleEntryForm> createState() => _ScheduleEntryFormState();
}

class _ScheduleEntryFormState extends ConsumerState<_ScheduleEntryForm> {
  late String _mediaItemId = widget.library.first.id;
  bool _weekly = true;
  int _dayOfWeek = DateTime.now().weekday % 7;
  DateTime _airDate = DateTime.now();
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  bool _saving = false;
  String? _error;

  String get _timeText =>
      '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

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
      await ref.read(mediaServerRemoteDataSourceProvider).createTvScheduleEntry(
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
                child: Text('${item.title}  ·  ${_typeLabel(item.contentType)}', overflow: TextOverflow.ellipsis),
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
