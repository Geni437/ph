import 'dart:async';

import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/theming/app_colors.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../core/widgets/premium_toast.dart';
import '../../../features/live_church/domain/entities/radio.dart';
import '../../../features/live_church/domain/entities/tv_channel.dart';
import '../../../features/live_church/presentation/providers/media_server_provider.dart';
import '../../../features/live_production/presentation/providers/radio_mic_controller.dart';
import '../../widgets/admin_form_dialog.dart';

const List<String> _weekdays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

const XTypeGroup _audioTypes = XTypeGroup(label: 'audio', extensions: ['mp3', 'm4a', 'wav', 'aac', 'ogg', 'flac']);

String _hhmm(int minutes) =>
    '${(minutes ~/ 60 % 24).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

String _duration(int? seconds) {
  if (seconds == null) return '';
  final int h = seconds ~/ 3600;
  final int m = (seconds % 3600) ~/ 60;
  return h > 0 ? '${h}h ${m.toString().padLeft(2, '0')}m' : '${m}m ${(seconds % 60).toString().padLeft(2, '0')}s';
}

String _clock(Duration d) {
  final String mm = (d.inMinutes % 60).toString().padLeft(2, '0');
  final String ss = (d.inSeconds % 60).toString().padLeft(2, '0');
  return d.inHours > 0 ? '${d.inHours}:$mm:$ss' : '$mm:$ss';
}

String _errorMessage(Object error) {
  if (error is DioException) {
    final Object? data = error.response?.data;
    if (data is Map && data['error'] is String) return data['error'] as String;
    if (error.response?.statusCode == 401) return "The media server refused this build's upload token.";
    if (error.response == null) return "Couldn't reach the media server.";
  }
  return 'Something went wrong. Please try again.';
}

String _kindLabel(RadioOnAirKind kind) => switch (kind) {
  RadioOnAirKind.live => 'LIVE · presenter',
  RadioOnAirKind.studio => 'LIVE · from the Studio',
  RadioOnAirKind.scheduled => 'Programme',
  RadioOnAirKind.rotation => 'Rotation',
  RadioOnAirKind.off => 'Off air',
};

/// Radio: what's on air, going live (a microphone or sound desk on this PC,
/// or the Studio's sound), the weekly programme, and the audio library that
/// plays in rotation the rest of the time.
class RadioDesktopScreen extends ConsumerStatefulWidget {
  const RadioDesktopScreen({super.key});

  @override
  ConsumerState<RadioDesktopScreen> createState() => _RadioDesktopScreenState();
}

class _RadioDesktopScreenState extends ConsumerState<RadioDesktopScreen> {
  String? _uploadingTitle;
  double _progress = 0;

  Future<void> _upload() async {
    final XFile? picked = await openFile(acceptedTypeGroups: [_audioTypes]);
    if (picked == null) return;
    final String title = picked.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
    setState(() {
      _uploadingTitle = title;
      _progress = 0;
    });
    try {
      await ref.read(mediaServerRemoteDataSourceProvider).uploadMedia(
        file: picked,
        title: title,
        contentType: 'radio_track',
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      ref.invalidate(mediaServerItemsProvider);
      if (mounted) showPremiumToast(context, 'Uploaded "$title". It joins the rotation.');
    } on Object catch (error) {
      if (mounted) showPremiumToast(context, '${_errorMessage(error)} Upload the same file again to resume.');
    } finally {
      if (mounted) setState(() => _uploadingTitle = null);
    }
  }

  Future<void> _addEntry(List<MediaServerItem> recordings, {String? itemId, bool live = false}) {
    return showAdminFormDialog(
      context: context,
      title: 'Add to the programme',
      child: _EntryForm(
        recordings: recordings,
        initialItemId: itemId,
        initialLive: live || recordings.isEmpty,
        onSaved: () {
          ref.invalidate(radioScheduleProvider);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  Future<void> _remove(RadioScheduleEntry entry) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Remove "${entry.title}" from the programme?',
      message: entry.isLive ? 'Members will no longer see this slot.' : 'The recording stays in the library.',
      confirmLabel: 'Remove',
      isDestructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(mediaServerRemoteDataSourceProvider).deleteRadioScheduleEntry(entry.id);
      ref.invalidate(radioScheduleProvider);
    } on Object catch (error) {
      if (mounted) showPremiumToast(context, _errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (!Env.isMediaServerConfigured) {
      return const Center(child: Text('The media server is not configured for this build (MEDIA_SERVER_BASE_URL).'));
    }
    final asyncLibrary = ref.watch(mediaServerItemsProvider);
    final asyncSchedule = ref.watch(radioScheduleProvider);
    final List<MediaServerItem> tracks =
        (asyncLibrary.value ?? const []).where((item) => item.contentType == 'radio_track').toList();
    final List<MediaServerItem> recordings = tracks.where((item) => item.isReady).toList();
    final bool busy = _uploadingTitle != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _OnAirBar(),
          if (Env.mediaServerAdminToken.isEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'This build has no upload token (env/admin.json), so going live, uploads and programme changes will be refused.',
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Card(
                    title: 'This week’s programme',
                    toolbar: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                        icon: const Icon(Icons.add),
                        label: const Text('Add to the programme'),
                        onPressed: () => _addEntry(recordings),
                      ),
                    ],
                    child: asyncSchedule.when(
                      data: (entries) => _Programme(entries: entries, onRemove: _remove),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Center(child: Text("Couldn't load the programme. ${_errorMessage(error)}")),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                SizedBox(
                  width: 360,
                  child: _Card(
                    title: 'Audio library',
                    toolbar: [
                      IconButton(
                        tooltip: 'Refresh',
                        icon: const Icon(Icons.refresh),
                        onPressed: () => ref
                          ..invalidate(mediaServerItemsProvider)
                          ..invalidate(radioScheduleProvider),
                      ),
                      IconButton(
                        tooltip: 'Upload audio',
                        icon: const Icon(Icons.upload_outlined),
                        onPressed: busy ? null : _upload,
                      ),
                    ],
                    child: asyncLibrary.when(
                      data: (_) => _Library(
                        tracks: tracks,
                        onSchedule: (item) => _addEntry(recordings, itemId: item.id),
                        onUpload: busy ? null : _upload,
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

/// The station's live strip: what's on now (olive rail colour, like the TV
/// channel), the presenter's Go live, and "Same as the Studio".
class _OnAirBar extends ConsumerStatefulWidget {
  const _OnAirBar();

  @override
  ConsumerState<_OnAirBar> createState() => _OnAirBarState();
}

class _OnAirBarState extends ConsumerState<_OnAirBar> {
  Timer? _tick;
  bool _savingFollow = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && ref.read(radioMicControllerProvider).since != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _setFollow(bool value) async {
    setState(() => _savingFollow = true);
    try {
      await ref.read(mediaServerRemoteDataSourceProvider).setRadioFollowStudio(followStudio: value);
      ref.invalidate(radioNowProvider);
    } on Object catch (error) {
      if (mounted) showPremiumToast(context, _errorMessage(error));
    } finally {
      if (mounted) setState(() => _savingFollow = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final RadioNow? now = ref.watch(radioNowProvider).value;
    final RadioMicState mic = ref.watch(radioMicControllerProvider);
    final mics = ref.read(radioMicControllerProvider.notifier);
    final bool onAirLive = now?.kind.isLive ?? false;
    final bool micBusy = mic.status != RadioMicStatus.off;
    const Color ink = Colors.white;
    final Color muted = Colors.white.withValues(alpha: 0.72);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(color: AppColors.railOlive, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: onAirLive ? const Color(0xFFE5484D) : (now == null || now.kind == RadioOnAirKind.off ? muted : AppColors.railAccent),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  now == null ? 'Checking the station…' : _kindLabel(now.kind).toUpperCase(),
                  style: text.labelSmall?.copyWith(color: muted, letterSpacing: 1.1, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  now == null
                      ? ''
                      : now.kind == RadioOnAirKind.off
                      ? 'The station isn’t running on the media server'
                      : (now.title.isEmpty ? 'Awaken Radio' : now.title),
                  style: text.titleMedium?.copyWith(color: ink, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Same as the Studio.
          Tooltip(
            message: 'While the Studio is live, the radio carries the service’s sound.',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Same as the Studio', style: text.bodyMedium?.copyWith(color: ink)),
                const SizedBox(width: AppSpacing.xs),
                Switch(
                  value: now?.followStudio ?? false,
                  activeThumbColor: AppColors.railAccent,
                  onChanged: now == null || _savingFollow ? null : _setFollow,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Container(width: 1, height: 40, color: Colors.white24),
          const SizedBox(width: AppSpacing.lg),
          // Go live from a microphone or sound desk on this PC.
          SizedBox(
            width: 260,
            child: mic.inputs == null
                ? Text('Looking for microphones…', style: text.bodyMedium?.copyWith(color: muted))
                : mic.inputs!.isEmpty
                ? Text('No microphone or sound input found on this PC.', style: text.bodyMedium?.copyWith(color: muted))
                : DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: mic.inputId,
                      isExpanded: true,
                      dropdownColor: AppColors.railOlive,
                      iconEnabledColor: ink,
                      style: text.bodyMedium?.copyWith(color: ink),
                      hint: Text('Choose a microphone', style: text.bodyMedium?.copyWith(color: muted)),
                      items: [
                        for (final input in mic.inputs!)
                          DropdownMenuItem(value: input.id, child: Text(input.name, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: micBusy ? null : (id) => id == null ? null : mics.selectInput(id),
                    ),
                  ),
          ),
          IconButton(
            tooltip: 'Look for microphones again',
            color: ink,
            onPressed: micBusy ? null : mics.loadInputs,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (micBusy)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE5484D),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 40),
                  ),
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: Text(
                    switch (mic.status) {
                      RadioMicStatus.starting => 'Starting…',
                      RadioMicStatus.reconnecting => 'Reconnecting…',
                      _ => 'End broadcast  ${_clock(DateTime.now().difference(mic.since ?? DateTime.now()))}',
                    },
                  ),
                  onPressed: mics.endBroadcast,
                ),
                if (mic.problem != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(mic.problem!, style: text.bodySmall?.copyWith(color: const Color(0xFFFFB4AB))),
                  ),
              ],
            )
          else
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.railAccent,
                foregroundColor: AppColors.railOlive,
                minimumSize: const Size(0, 40),
              ),
              icon: const Icon(Icons.mic),
              label: const Text('Go live'),
              onPressed: mic.input == null ? null : mics.goLive,
            ),
        ],
      ),
    );
  }
}

/// The next seven days, starting today: each day's slots in time order.
class _Programme extends StatelessWidget {
  const _Programme({required this.entries, required this.onRemove});

  final List<RadioScheduleEntry> entries;
  final void Function(RadioScheduleEntry) onRemove;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (entries.isEmpty) {
      return Center(
        child: Text(
          'Nothing scheduled yet. Uploaded audio plays in rotation around the clock;\n'
          'add programmes for set times, or live slots for presenters and services.',
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      );
    }
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final List<Widget> rows = [];
    for (int i = 0; i < 7; i++) {
      final DateTime day = today.add(Duration(days: i));
      final List<RadioScheduleEntry> airing = entries.where((e) => e.airsOn(day)).toList()
        ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.md, bottom: AppSpacing.xs),
          child: Text(
            i == 0 ? 'Today · ${_weekdays[day.weekday % 7]}' : (i == 1 ? 'Tomorrow · ${_weekdays[day.weekday % 7]}' : _weekdays[day.weekday % 7]),
            style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      );
      if (airing.isEmpty) {
        rows.add(Text('Rotation all day', style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)));
      }
      for (final RadioScheduleEntry entry in airing) {
        final int start = entry.startMinutes;
        final Duration? length = entry.length;
        rows.add(
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: SizedBox(
              width: 96,
              child: Text(
                length == null ? _hhmm(start) : '${_hhmm(start)}–${_hhmm(start + length.inMinutes)}',
                style: text.bodyMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
            title: Text(entry.title, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              [
                if (entry.isLive) 'Live' else 'Recording · ${entry.mediaTitle ?? ''}',
                if (entry.airDate != null) 'once' else 'every week',
              ].join(' · '),
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              tooltip: 'Remove',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => onRemove(entry),
            ),
          ),
        );
      }
    }
    return ListView(children: rows);
  }
}

class _Library extends StatelessWidget {
  const _Library({required this.tracks, required this.onSchedule, required this.onUpload});

  final List<MediaServerItem> tracks;
  final void Function(MediaServerItem) onSchedule;
  final VoidCallback? onUpload;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (tracks.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Upload worship, sermons and shows (MP3, M4A, WAV). They play in rotation whenever nothing else is on.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(onPressed: onUpload, icon: const Icon(Icons.upload_outlined), label: const Text('Upload audio')),
          ],
        ),
      );
    }
    return ListView.separated(
      itemCount: tracks.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final MediaServerItem track = tracks[index];
        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.graphic_eq, color: scheme.onSurfaceVariant),
          title: Text(track.title, overflow: TextOverflow.ellipsis),
          subtitle: Text(track.isReady ? (_duration(track.durationSeconds).isEmpty ? 'Ready' : _duration(track.durationSeconds)) : 'Processing…'),
          trailing: IconButton(
            tooltip: 'Schedule at a set time',
            icon: const Icon(Icons.event_outlined),
            onPressed: track.isReady ? () => onSchedule(track) : null,
          ),
        );
      },
    );
  }
}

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
        color: Theme.of(context).brightness == Brightness.dark ? scheme.surfaceContainer : scheme.surfaceContainerLowest,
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
            Expanded(child: Padding(padding: const EdgeInsets.only(right: AppSpacing.sm), child: child)),
          ],
        ),
      ),
    );
  }
}

/// A programme slot: a recording at a set time, or a live slot (presenter or
/// service), every week or once.
class _EntryForm extends ConsumerStatefulWidget {
  const _EntryForm({required this.recordings, required this.onSaved, required this.initialLive, this.initialItemId});

  final List<MediaServerItem> recordings;
  final String? initialItemId;
  final bool initialLive;
  final VoidCallback onSaved;

  @override
  ConsumerState<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends ConsumerState<_EntryForm> {
  late bool _live = widget.initialLive;
  late String? _mediaItemId = widget.initialItemId ?? widget.recordings.firstOrNull?.id;
  late final TextEditingController _title = TextEditingController(
    text: widget.initialItemId == null
        ? ''
        : widget.recordings.where((r) => r.id == widget.initialItemId).firstOrNull?.title ?? '',
  );
  final TextEditingController _description = TextEditingController();
  int _durationMinutes = 60;
  bool _weekly = true;
  int _dayOfWeek = DateTime.now().weekday % 7;
  DateTime _airDate = DateTime.now();
  TimeOfDay _time = const TimeOfDay(hour: 19, minute: 0);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  String get _timeText => '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

  String get _dateText =>
      '${_airDate.year}-${_airDate.month.toString().padLeft(2, '0')}-${_airDate.day.toString().padLeft(2, '0')}';

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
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
    if (_title.text.trim().isEmpty) {
      setState(() => _error = 'Give the programme a name members will see.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(mediaServerRemoteDataSourceProvider).createRadioScheduleEntry(
        title: _title.text.trim(),
        description: _description.text.trim().isEmpty ? null : _description.text.trim(),
        isLive: _live,
        mediaItemId: _live ? null : _mediaItemId,
        durationMinutes: _live ? _durationMinutes : null,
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
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: const Text('Recording'), enabled: widget.recordings.isNotEmpty),
            const ButtonSegment(value: true, label: Text('Live')),
          ],
          selected: {_live},
          onSelectionChanged: (s) => setState(() => _live = s.first),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _title,
          decoration: const InputDecoration(labelText: 'Programme name, e.g. Morning Devotion'),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _description,
          decoration: const InputDecoration(labelText: 'Short description (optional)'),
        ),
        const SizedBox(height: AppSpacing.md),
        if (_live)
          DropdownButtonFormField<int>(
            initialValue: _durationMinutes,
            decoration: const InputDecoration(
              labelText: 'Length',
              helperText: 'Go live from Radio (or turn on “Same as the Studio”) at this time.',
            ),
            items: [
              for (final int m in const [15, 30, 45, 60, 90, 120, 180])
                DropdownMenuItem(
                  value: m,
                  child: Text(switch (m) {
                    < 60 => '$m minutes',
                    60 => '1 hour',
                    90 => '1½ hours',
                    _ => '${m ~/ 60} hours',
                  }),
                ),
            ],
            onChanged: (m) => setState(() => _durationMinutes = m!),
          )
        else
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _mediaItemId,
            decoration: const InputDecoration(labelText: 'Recording'),
            items: [
              for (final item in widget.recordings)
                DropdownMenuItem(value: item.id, child: Text(item.title, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (id) => setState(() {
              _mediaItemId = id;
              if (_title.text.trim().isEmpty) {
                _title.text = widget.recordings.where((r) => r.id == id).firstOrNull?.title ?? '';
              }
            }),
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
            items: [for (int i = 0; i < 7; i++) DropdownMenuItem(value: i, child: Text(_weekdays[i]))],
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
          label: Text('Starts at ${_time.format(context)} (church local time)'),
          onPressed: _pickTime,
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(_error!, style: text.bodyMedium?.copyWith(color: scheme.error)),
        ],
        const SizedBox(height: AppSpacing.lg),
        FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Add to the programme')),
      ],
    );
  }
}
