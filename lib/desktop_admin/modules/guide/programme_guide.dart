import 'dart:async';

import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../core/theming/app_colors.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/live_church/domain/entities/radio.dart';
import '../../../features/live_church/domain/entities/tv_channel.dart';
import '../../../features/live_church/presentation/providers/media_server_provider.dart';
import '../../widgets/admin_desktop_toast.dart';
import '../../widgets/control_room_theme.dart';
import '../../widgets/media_item_actions.dart';
import '../../widgets/media_upload_status.dart';
import 'guide_model.dart';

// The programme guide: both channels on one day's timeline, the way a TV
// guide reads. Files are dragged from the library onto a channel at the time
// they should air; each block is as long as its file, so where one ends and
// the next begins is visible at a glance. A dark control-room panel, like the
// Studio and the radio desk.

const List<String> _weekdayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
const List<String> _monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

const double _labelWidth = 176;
const double _minRowHeight = 88;
const double _maxRowHeight = 180;
const double _rulerHeight = 36;
const List<double> _zooms = [2, 3, 4, 6, 9];

const Color _ink = AppColors.studioInk;
const Color _muted = AppColors.studioMuted;
const Color _line = AppColors.studioLine;
const Color _onAir = AppColors.railAccent;
const Color _live = AppColors.tallyProgram;

const XTypeGroup _tvFiles = XTypeGroup(
  label: 'video or audio',
  extensions: ['mp4', 'mov', 'm4v', 'mkv', 'webm', 'mp3', 'm4a', 'wav', 'aac'],
);
const XTypeGroup _radioFiles = XTypeGroup(label: 'audio', extensions: ['mp3', 'm4a', 'wav', 'aac', 'ogg', 'flac']);

/// What's being dragged onto the timeline.
sealed class _Drag {
  const _Drag();
  GuideChannel get channel;
  int get lengthMinutes;
  String get title;
}

/// A file from the library.
class _FileDrag extends _Drag {
  const _FileDrag(this.item, this.channel);
  final MediaServerItem item;
  @override
  final GuideChannel channel;
  @override
  int get lengthMinutes =>
      item.durationSeconds == null ? unknownLengthMinutes : (item.durationSeconds! / 60).ceil().clamp(1, minutesPerDay);
  @override
  String get title => item.title;
}

/// A new radio live slot.
class _LiveSlotDrag extends _Drag {
  const _LiveSlotDrag();
  @override
  GuideChannel get channel => GuideChannel.radio;
  @override
  int get lengthMinutes => 60;
  @override
  String get title => 'Live slot';
}

/// A programme already on the timeline, being moved.
class _MoveDrag extends _Drag {
  const _MoveDrag(this.block);
  final GuideBlock block;
  @override
  GuideChannel get channel => block.channel;
  @override
  int get lengthMinutes => block.lengthMinutes;
  @override
  String get title => block.title;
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

String _dayLabel(DateTime day, int offset) {
  final String name = offset == 0
      ? 'Today'
      : (offset == 1 ? 'Tomorrow' : _weekdayNames[day.weekday % 7].substring(0, 3));
  return '$name ${day.day} ${_monthNames[day.month - 1]}';
}

/// The guide, as a page of its own or embedded (the 24/7 channel tab).
class ProgrammeGuide extends ConsumerStatefulWidget {
  const ProgrammeGuide({super.key, @visibleForTesting this.mediaServerConfigured, @visibleForTesting this.now});

  /// Tests set these; the app reads the build's settings and the clock.
  final bool? mediaServerConfigured;
  final DateTime Function()? now;

  @override
  ConsumerState<ProgrammeGuide> createState() => _ProgrammeGuideState();
}

class _ProgrammeGuideState extends ConsumerState<ProgrammeGuide> {
  final ScrollController _scroll = ScrollController();
  final FocusNode _focus = FocusNode(debugLabel: 'programme guide');
  Timer? _tick;
  int _dayOffset = 0;
  int _zoom = 2; // index into _zooms
  bool _weekly = true;
  String? _selectedId;
  bool _scrolledToNow = false;

  /// While dragging over a channel: where the drop would land.
  ({GuideChannel channel, int start, int length, String title})? _ghost;

  /// A live slot being resized: its id and new length.
  ({String id, int length})? _resizing;

  DateTime get _now => (widget.now ?? DateTime.now)();
  double get _ppm => _zooms[_zoom];
  DateTime get _day => DateUtils.dateOnly(_now).add(Duration(days: _dayOffset));

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _scrollToNow() {
    if (_scrolledToNow || !_scroll.hasClients) return;
    _scrolledToNow = true;
    final int minute = _now.hour * 60 + _now.minute;
    _scroll.jumpTo(((minute - 60) * _ppm).clamp(0, _scroll.position.maxScrollExtent));
  }

  void _setZoom(int index) {
    if (!_scroll.hasClients) return setState(() => _zoom = index);
    // Keep the middle of the view on the same time.
    final double width = _scroll.position.viewportDimension;
    final double centreMinute = (_scroll.offset + width / 2) / _ppm;
    setState(() => _zoom = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo((centreMinute * _ppm - width / 2).clamp(0, _scroll.position.maxScrollExtent));
      }
    });
  }

  void _refresh() => ref
    ..invalidate(tvScheduleProvider)
    ..invalidate(radioScheduleProvider)
    ..invalidate(radioNowProvider);

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    try {
      await action();
      _refresh();
      if (done != null && mounted) showAdminDesktopToast(context, done);
    } on Object catch (error) {
      if (mounted) showAdminDesktopToast(context, _errorMessage(error), isError: true);
    }
  }

  /// Where it repeats: this weekday every week, or only this date.
  ({int? dayOfWeek, String? airDate}) get _when =>
      _weekly ? (dayOfWeek: _day.weekday % 7, airDate: null) : (dayOfWeek: null, airDate: ymd(_day));

  Future<void> _drop(_Drag drag, int start) async {
    final datasource = ref.read(mediaServerRemoteDataSourceProvider);
    final String time = hhmm(start);
    final ({int? dayOfWeek, String? airDate}) when = _when;
    final String repeat = _weekly ? 'every ${_weekdayNames[_day.weekday % 7]}' : 'on ${_dayLabel(_day, 2)}';
    switch (drag) {
      case _MoveDrag(:final block):
        if (block.startMinute == start) return;
        await _run(
          () => block.channel == GuideChannel.tv
              ? datasource.moveTvScheduleEntry(block.id, startTime: time)
              : datasource.moveRadioScheduleEntry(block.id, startTime: time),
          done: 'Moved "${block.title}" to $time',
        );
      case _FileDrag(:final item, :final channel):
        await _run(
          () async {
            if (channel == GuideChannel.tv) {
              await datasource.createTvScheduleEntry(
                mediaItemId: item.id,
                startTime: time,
                dayOfWeek: when.dayOfWeek,
                airDate: when.airDate,
              );
            } else {
              await datasource.createRadioScheduleEntry(
                title: item.title,
                isLive: false,
                mediaItemId: item.id,
                startTime: time,
                dayOfWeek: when.dayOfWeek,
                airDate: when.airDate,
              );
            }
          },
          done: '"${item.title}" airs at $time $repeat',
        );
      case _LiveSlotDrag():
        final String? title = await _askLiveTitle();
        if (title == null) return;
        await _run(
          () => datasource.createRadioScheduleEntry(
            title: title,
            isLive: true,
            durationMinutes: 60,
            startTime: time,
            dayOfWeek: when.dayOfWeek,
            airDate: when.airDate,
          ),
          done: '"$title" is live at $time $repeat',
        );
    }
  }

  Future<String?> _askLiveTitle() async {
    final TextEditingController name = TextEditingController(text: 'Live show');
    final String? title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Name the live slot'),
        content: SizedBox(
          width: 360,
          child: TextField(
            controller: name,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'What members see in the programme',
              helperText: 'An hour long; drag its right edge to change that.',
            ),
            onSubmitted: (v) => Navigator.of(context).pop(v),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(name.text), child: const Text('Add live slot')),
        ],
      ),
    );
    name.dispose();
    return title == null || title.trim().isEmpty ? null : title.trim();
  }

  Future<void> _remove(GuideBlock block) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Take "${block.title}" off the ${block.channel.label} schedule?',
      message: block.weekly
          ? 'It stops airing every ${_weekdayNames[block.dayOfWeek ?? 0]}. The file stays in the library.'
          : 'It won’t air on that date. The file stays in the library.',
      confirmLabel: 'Take off',
      isDestructive: true,
    );
    if (!confirmed) return;
    final datasource = ref.read(mediaServerRemoteDataSourceProvider);
    await _run(
      () => block.channel == GuideChannel.tv
          ? datasource.deleteTvScheduleEntry(block.id)
          : datasource.deleteRadioScheduleEntry(block.id),
      done: 'Took "${block.title}" off',
    );
    if (mounted) setState(() => _selectedId = null);
  }

  Future<void> _moveToDay(GuideBlock block, int dayOfWeek) async {
    final datasource = ref.read(mediaServerRemoteDataSourceProvider);
    await _run(
      () => block.channel == GuideChannel.tv
          ? datasource.moveTvScheduleEntry(block.id, dayOfWeek: dayOfWeek)
          : datasource.moveRadioScheduleEntry(block.id, dayOfWeek: dayOfWeek),
      done: '"${block.title}" now airs every ${_weekdayNames[dayOfWeek]}',
    );
  }

  Future<void> _resizeDone(GuideBlock block, int minutes) async {
    setState(() => _resizing = null);
    if (minutes == block.lengthMinutes) return;
    await _run(
      () => ref.read(mediaServerRemoteDataSourceProvider).moveRadioScheduleEntry(block.id, durationMinutes: minutes),
      done: '"${block.title}" is now ${lengthWords(minutes)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!(widget.mediaServerConfigured ?? Env.isMediaServerConfigured)) {
      return const Center(child: Text('The media server is not configured for this build (MEDIA_SERVER_BASE_URL).'));
    }
    final List<TvScheduleEntry> tvEntries = ref.watch(tvScheduleProvider).value ?? const [];
    final List<RadioScheduleEntry> radioEntries = ref.watch(radioScheduleProvider).value ?? const [];
    final bool loading = ref.watch(tvScheduleProvider).isLoading && tvEntries.isEmpty;
    final Map<GuideChannel, List<GuideBlock>> blocks = {
      for (final GuideChannel c in GuideChannel.values) c: blocksForDay(_day, c, tv: tvEntries, radio: radioEntries),
    };
    final GuideBlock? selected = blocks.values.expand((b) => b).where((b) => b.id == _selectedId).firstOrNull;
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToNow());

    return Theme(
      data: controlRoomTheme(Theme.of(context)),
      child: Builder(
        builder: (context) => Focus(
          focusNode: _focus,
          autofocus: true,
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent &&
                selected != null &&
                (event.logicalKey == LogicalKeyboardKey.delete || event.logicalKey == LogicalKeyboardKey.backspace)) {
              unawaited(_remove(selected));
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: ColoredBox(
            color: AppColors.studioGround,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Toolbar(
                          day: _day,
                          dayOffset: _dayOffset,
                          weekly: _weekly,
                          zoom: _zoom,
                          onDay: (i) => setState(() {
                            _dayOffset = i;
                            _selectedId = null;
                          }),
                          onWeekly: (v) => setState(() => _weekly = v),
                          onZoom: _setZoom,
                          onNow: () {
                            setState(() => _dayOffset = 0);
                            _scrolledToNow = false;
                            _scrollToNow();
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Expanded(
                          child: _Panel(
                            child: loading
                                ? const Center(child: CircularProgressIndicator())
                                : _Timeline(
                                    scroll: _scroll,
                                    ppm: _ppm,
                                    blocks: blocks,
                                    nowMinute: _dayOffset == 0 ? _now.hour * 60 + _now.minute : null,
                                    selectedId: _selectedId,
                                    ghost: _ghost,
                                    resizing: _resizing,
                                    onSelect: (b) {
                                      _focus.requestFocus();
                                      setState(() => _selectedId = b?.id);
                                    },
                                    onHover: (g) => setState(() => _ghost = g),
                                    onDrop: (drag, start) {
                                      setState(() => _ghost = null);
                                      unawaited(_drop(drag, start));
                                    },
                                    onResize: (b, length) => setState(() => _resizing = (id: b.id, length: length)),
                                    onResizeEnd: _resizeDone,
                                  ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _DetailBar(
                          block: selected,
                          weekly: _weekly,
                          day: _day,
                          onRemove: selected == null ? null : () => _remove(selected),
                          onMoveToDay: selected == null || !selected.weekly ? null : (d) => _moveToDay(selected, d),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  SizedBox(
                    width: 340,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Preview(
                          tvNow: blocks[GuideChannel.tv]!
                              .where((b) => _dayOffset == 0 && b.isOnAirAt(_now.hour * 60 + _now.minute))
                              .firstOrNull,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const Expanded(child: _Library()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.studioPanel,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _line),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Padding(padding: padding, child: child),
    ),
  );
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.day,
    required this.dayOffset,
    required this.weekly,
    required this.zoom,
    required this.onDay,
    required this.onWeekly,
    required this.onZoom,
    required this.onNow,
  });

  final DateTime day;
  final int dayOffset;
  final bool weekly;
  final int zoom;
  final ValueChanged<int> onDay;
  final ValueChanged<bool> onWeekly;
  final ValueChanged<int> onZoom;
  final VoidCallback onNow;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final DateTime today = day.subtract(Duration(days: dayOffset));
    return Row(
      children: [
        Text(
          'Guide',
          style: text.headlineSmall?.copyWith(color: _ink, fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < 7; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: ChoiceChip(
                      label: Text(_dayLabel(today.add(Duration(days: i)), i)),
                      selected: i == dayOffset,
                      showCheckmark: false,
                      backgroundColor: AppColors.studioPanel,
                      selectedColor: Theme.of(context).colorScheme.secondaryContainer,
                      side: BorderSide(color: i == dayOffset ? _onAir : _line),
                      labelStyle: TextStyle(
                        color: i == dayOffset ? _onAir : _ink,
                        fontWeight: i == dayOffset ? FontWeight.w800 : FontWeight.w600,
                      ),
                      onSelected: (_) => onDay(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Tooltip(
          message: 'What a file dropped on the guide does',
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text('Every ${_weekdayNames[day.weekday % 7]}')),
              const ButtonSegment(value: false, label: Text('This date only')),
            ],
            selected: {weekly},
            showSelectedIcon: false,
            onSelectionChanged: (s) => onWeekly(s.first),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        IconButton(
          tooltip: 'Zoom out',
          onPressed: zoom > 0 ? () => onZoom(zoom - 1) : null,
          icon: const Icon(Icons.zoom_out),
        ),
        IconButton(
          tooltip: 'Zoom in',
          onPressed: zoom < _zooms.length - 1 ? () => onZoom(zoom + 1) : null,
          icon: const Icon(Icons.zoom_in),
        ),
        TextButton.icon(onPressed: onNow, icon: const Icon(Icons.my_location, size: 18), label: const Text('Now')),
      ],
    );
  }
}

/// Channel labels on the left; the ruler and channel rows scroll sideways
/// together through the 24 hours.
class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.scroll,
    required this.ppm,
    required this.blocks,
    required this.nowMinute,
    required this.selectedId,
    required this.ghost,
    required this.resizing,
    required this.onSelect,
    required this.onHover,
    required this.onDrop,
    required this.onResize,
    required this.onResizeEnd,
  });

  final ScrollController scroll;
  final double ppm;
  final Map<GuideChannel, List<GuideBlock>> blocks;
  final int? nowMinute;
  final String? selectedId;
  final ({GuideChannel channel, int start, int length, String title})? ghost;
  final ({String id, int length})? resizing;
  final ValueChanged<GuideBlock?> onSelect;
  final ValueChanged<({GuideChannel channel, int start, int length, String title})?> onHover;
  final void Function(_Drag drag, int start) onDrop;
  final void Function(GuideBlock block, int length) onResize;
  final void Function(GuideBlock block, int length) onResizeEnd;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final double width = minutesPerDay * ppm;
    return LayoutBuilder(
      builder: (context, constraints) {
        final double rowHeight =
            ((constraints.maxHeight - _rulerHeight - 24) / GuideChannel.values.length - AppSpacing.sm).clamp(
              _minRowHeight,
              _maxRowHeight,
            );
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: _labelWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: _rulerHeight),
                  for (final GuideChannel c in GuideChannel.values)
                    Container(
                      height: rowHeight,
                      margin: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.sm, AppSpacing.sm),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.studioGround,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _line),
                      ),
                      child: Row(
                        children: [
                          Text(
                            c.number,
                            style: text.titleSmall?.copyWith(
                              color: _muted,
                              fontFeatures: _tabular,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              c.label,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleMedium?.copyWith(color: _ink, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Scrollbar(
                controller: scroll,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: scroll,
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: width,
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            _Ruler(ppm: ppm),
                            for (final GuideChannel c in GuideChannel.values)
                              Padding(
                                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                child: _ChannelRow(
                                  height: rowHeight,
                                  channel: c,
                                  ppm: ppm,
                                  blocks: blocks[c]!,
                                  nowMinute: nowMinute,
                                  selectedId: selectedId,
                                  ghost: ghost?.channel == c ? ghost : null,
                                  resizing: resizing,
                                  onSelect: onSelect,
                                  onHover: onHover,
                                  onDrop: onDrop,
                                  onResize: onResize,
                                  onResizeEnd: onResizeEnd,
                                ),
                              ),
                          ],
                        ),
                        if (nowMinute != null)
                          Positioned(
                            left: nowMinute! * ppm - 1,
                            top: _rulerHeight - 8,
                            bottom: 0,
                            child: IgnorePointer(
                              child: Container(width: 2, color: _live),
                            ),
                          ),
                        if (nowMinute != null)
                          Positioned(
                            left: nowMinute! * ppm - 22,
                            top: 2,
                            child: IgnorePointer(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: _live, borderRadius: BorderRadius.circular(999)),
                                child: Text(
                                  hhmm(nowMinute!),
                                  style: text.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: _tabular,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Half-hour marks across the top, labelled every half hour (or every hour
/// when zoomed out).
class _Ruler extends StatelessWidget {
  const _Ruler({required this.ppm});

  final double ppm;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.labelMedium?.copyWith(color: _muted, fontFeatures: _tabular);
    final int labelEvery = ppm < 3 ? 60 : 30;
    return SizedBox(
      height: _rulerHeight,
      child: Stack(
        children: [
          for (int m = 0; m < minutesPerDay; m += 30)
            Positioned(
              left: m * ppm,
              top: m % 60 == 0 ? 22 : 28,
              bottom: 0,
              child: Container(width: 1, color: m % 60 == 0 ? _muted : _line),
            ),
          for (int m = 0; m < minutesPerDay; m += labelEvery)
            Positioned(
              left: m * ppm + 6,
              top: 6,
              child: Text(hhmm(m), style: style),
            ),
        ],
      ),
    );
  }
}

class _ChannelRow extends StatefulWidget {
  const _ChannelRow({
    required this.height,
    required this.channel,
    required this.ppm,
    required this.blocks,
    required this.nowMinute,
    required this.selectedId,
    required this.ghost,
    required this.resizing,
    required this.onSelect,
    required this.onHover,
    required this.onDrop,
    required this.onResize,
    required this.onResizeEnd,
  });

  final double height;
  final GuideChannel channel;
  final double ppm;
  final List<GuideBlock> blocks;
  final int? nowMinute;
  final String? selectedId;
  final ({GuideChannel channel, int start, int length, String title})? ghost;
  final ({String id, int length})? resizing;
  final ValueChanged<GuideBlock?> onSelect;
  final ValueChanged<({GuideChannel channel, int start, int length, String title})?> onHover;
  final void Function(_Drag drag, int start) onDrop;
  final void Function(GuideBlock block, int length) onResize;
  final void Function(GuideBlock block, int length) onResizeEnd;

  @override
  State<_ChannelRow> createState() => _ChannelRowState();
}

class _ChannelRowState extends State<_ChannelRow> {
  final GlobalKey _key = GlobalKey();

  /// The snapped start for a drag whose pointer is at [global].
  int _startFor(_Drag drag, Offset global) {
    final RenderBox box = _key.currentContext!.findRenderObject()! as RenderBox;
    final double x = box.globalToLocal(global).dx;
    // The pointer holds the block near its left edge.
    final int raw = (x / widget.ppm).round() - 4;
    return snapStart(
      raw,
      drag.lengthMinutes,
      widget.blocks.where((b) => b.startMinute >= 0 || b.endMinute > 0).toList(),
      ignoreId: drag is _MoveDrag ? drag.block.id : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String gapLabel = widget.channel == GuideChannel.tv ? 'Filler' : 'Rotation';
    return DragTarget<_Drag>(
      onWillAcceptWithDetails: (details) => details.data.channel == widget.channel,
      onMove: (details) {
        if (details.data.channel != widget.channel) return;
        widget.onHover((
          channel: widget.channel,
          start: _startFor(details.data, details.offset),
          length: details.data.lengthMinutes,
          title: details.data.title,
        ));
      },
      onLeave: (_) => widget.onHover(null),
      onAcceptWithDetails: (details) => widget.onDrop(details.data, _startFor(details.data, details.offset)),
      builder: (context, candidates, rejected) {
        final bool wanted = candidates.isNotEmpty;
        final bool refused = rejected.isNotEmpty;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => widget.onSelect(null),
          child: Container(
            key: _key,
            height: widget.height,
            decoration: BoxDecoration(
              color: wanted ? _onAir.withValues(alpha: 0.06) : AppColors.studioGround.withValues(alpha: 0.5),
              border: Border.symmetric(
                horizontal: BorderSide(color: refused ? _live : (wanted ? _onAir : _line)),
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (widget.blocks.isEmpty && !wanted)
                  Positioned.fill(
                    child: Center(
                      child: Text(
                        '$gapLabel all day. Drag a file from the library onto this row to schedule it.',
                        style: text.bodyMedium?.copyWith(color: _muted),
                      ),
                    ),
                  ),
                for (final GuideBlock b in widget.blocks) _block(context, b),
                if (widget.ghost case final g?)
                  Positioned(
                    left: g.start * widget.ppm,
                    width: (g.length * widget.ppm).clamp(24, double.infinity),
                    top: 6,
                    bottom: 6,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: _onAir.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _onAir, width: 2),
                        ),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${hhmm(g.start)}–${hhmm(g.start + g.length)}  ${g.title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(
                            color: _onAir,
                            fontWeight: FontWeight.w800,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _block(BuildContext context, GuideBlock b) {
    final int length = widget.resizing?.id == b.id ? widget.resizing!.length : b.lengthMinutes;
    final GuideBlock shown = length == b.lengthMinutes ? b : b.copyWith(lengthMinutes: length);
    final bool onAir = widget.nowMinute != null && shown.isOnAirAt(widget.nowMinute!);
    final bool selected = widget.selectedId == b.id;
    final double left = shown.startMinute * widget.ppm;
    final double fullWidth = (shown.lengthMinutes * widget.ppm).clamp(16, double.infinity);
    final double airedWidth = ((shown.airedEndMinute - shown.startMinute) * widget.ppm).clamp(16, double.infinity);
    final Widget tile = _BlockTile(
      block: shown,
      onAir: onAir,
      selected: selected,
      airedWidth: airedWidth,
      fullWidth: fullWidth,
    );
    return Positioned(
      left: left,
      width: fullWidth,
      top: 6,
      bottom: 6,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Draggable<_Drag>(
              data: _MoveDrag(b),
              dragAnchorStrategy: pointerDragAnchorStrategy,
              feedback: _DragFeedback(title: b.title, lengthMinutes: b.lengthMinutes, ppm: widget.ppm),
              childWhenDragging: Opacity(opacity: 0.3, child: tile),
              child: MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: GestureDetector(onTap: () => widget.onSelect(b), child: tile),
              ),
            ),
          ),
          if (b.isLive)
            Positioned(
              right: -4,
              top: 0,
              bottom: 0,
              width: 10,
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeColumn,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (d) {
                    final int current = widget.resizing?.id == b.id ? widget.resizing!.length : b.lengthMinutes;
                    final double minutes = current + d.delta.dx / widget.ppm;
                    widget.onResize(b, minutes.round().clamp(5, 720));
                  },
                  onHorizontalDragEnd: (_) {
                    final int current = widget.resizing?.id == b.id ? widget.resizing!.length : b.lengthMinutes;
                    widget.onResizeEnd(b, ((current / 5).round() * 5).clamp(5, 720));
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A programme on the timeline. The part that won't air (cut off by the next
/// programme) is hatched; an unmeasured length has a dashed look.
class _BlockTile extends StatelessWidget {
  const _BlockTile({
    required this.block,
    required this.onAir,
    required this.selected,
    required this.airedWidth,
    required this.fullWidth,
  });

  final GuideBlock block;
  final bool onAir;
  final bool selected;
  final double airedWidth;
  final double fullWidth;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final Color accent = block.isLive ? _live : _onAir;
    final Color fill = onAir
        ? accent.withValues(alpha: 0.24)
        : (block.isLive ? _live.withValues(alpha: 0.12) : AppColors.studioRaised);
    final Color edge = selected ? _ink : (onAir ? accent : (block.isLive ? _live.withValues(alpha: 0.6) : _line));
    final String times = '${hhmm(block.startMinute)}–${hhmm(block.airedEndMinute)}';
    return Tooltip(
      message: [
        block.title,
        times,
        if (!block.lengthKnown) 'length not measured yet',
        if (block.cutAtMinute != null) 'cut off by the next programme at ${hhmm(block.cutAtMinute!)}',
      ].join('\n'),
      waitDuration: const Duration(milliseconds: 600),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            width: airedWidth,
            top: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: edge, width: onAir || selected ? 2 : 1),
              ),
              child: airedWidth < 40
                  ? null
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (block.isLive) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(color: _live, borderRadius: BorderRadius.circular(4)),
                                child: Text(
                                  'LIVE',
                                  style: text.labelSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Expanded(
                              child: Text(
                                block.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleSmall?.copyWith(
                                  color: onAir ? accent : _ink,
                                  fontWeight: onAir ? FontWeight.w800 : FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            times,
                            if (block.lengthKnown) lengthWords(block.lengthMinutes) else 'length not measured yet',
                            if (block.detail != null && !block.isLive) block.detail!,
                          ].join('  ·  '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: onAir ? accent : _muted, fontFeatures: _tabular),
                        ),
                      ],
                    ),
            ),
          ),
          if (block.cutAtMinute != null && airedWidth >= 40)
            Positioned(
              left: airedWidth - 22,
              top: 4,
              child: Tooltip(
                message: 'Cut off at ${hhmm(block.cutAtMinute!)} by the next programme',
                child: const Icon(Icons.content_cut, size: 14, color: AppColors.studioWarn),
              ),
            ),
        ],
      ),
    );
  }
}

/// What follows the pointer while dragging: the programme at its real length.
class _DragFeedback extends StatelessWidget {
  const _DragFeedback({required this.title, required this.lengthMinutes, required this.ppm});

  final String title;
  final int lengthMinutes;
  final double ppm;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Transform.translate(
      offset: Offset(-4 * ppm, -24),
      child: Container(
        width: (lengthMinutes * ppm).clamp(80, 480),
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: AppColors.studioRaised.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _onAir, width: 2),
        ),
        child: Text(
          '$title  ·  ${lengthWords(lengthMinutes)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
    ),
  );
}

/// The selected programme, like the guide's information bar: its title and
/// times, how it repeats, and what can be done with it.
class _DetailBar extends StatelessWidget {
  const _DetailBar({required this.block, required this.weekly, required this.day, this.onRemove, this.onMoveToDay});

  final GuideBlock? block;
  final bool weekly;
  final DateTime day;
  final VoidCallback? onRemove;
  final ValueChanged<int>? onMoveToDay;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final GuideBlock? b = block;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.studioPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _line),
      ),
      child: b == null
          ? Row(
              children: [
                const Icon(Icons.touch_app_outlined, color: _muted, size: 20),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Drag files from the library onto a channel at the time they should air. '
                    'Drag a programme to move it; click it for details. Gaps play '
                    '${weekly ? 'filler on TV and the rotation on the radio' : 'filler and the rotation'}.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium?.copyWith(color: _muted),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleLarge?.copyWith(color: _ink, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        [
                          b.channel.label,
                          b.weekly ? 'every ${_weekdayNames[b.dayOfWeek ?? 0]}' : 'once, ${b.airDate}',
                          if (b.isLive) 'live slot: drag its right edge to change the length',
                          if (b.cutAtMinute != null) 'the next programme cuts it off',
                          if (!b.lengthKnown) 'length not measured yet',
                        ].join('  ·  '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: _muted),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${hhmm(b.startMinute)} – ${hhmm(b.airedEndMinute)}',
                  style: text.titleLarge?.copyWith(color: _onAir, fontWeight: FontWeight.w800, fontFeatures: _tabular),
                ),
                const SizedBox(width: AppSpacing.lg),
                if (onMoveToDay != null)
                  PopupMenuButton<int>(
                    tooltip: 'Move to another day',
                    onSelected: onMoveToDay,
                    itemBuilder: (context) => [
                      for (int d = 0; d < 7; d++)
                        if (d != b.dayOfWeek) PopupMenuItem(value: d, child: Text('Every ${_weekdayNames[d]}')),
                    ],
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.event_repeat, size: 18, color: _ink),
                          SizedBox(width: 6),
                          Text(
                            'Move to…',
                            style: TextStyle(color: _ink, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: onRemove,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _live,
                    side: const BorderSide(color: _line),
                  ),
                  icon: const Icon(Icons.event_busy_outlined, size: 18),
                  label: const Text('Take off'),
                ),
              ],
            ),
    );
  }
}

/// The little monitor in the corner: a still of what the TV channel is
/// airing, refreshed every few seconds, and what the radio is playing.
class _Preview extends ConsumerStatefulWidget {
  const _Preview({required this.tvNow});

  final GuideBlock? tvNow;

  @override
  ConsumerState<_Preview> createState() => _PreviewState();
}

class _PreviewState extends ConsumerState<_Preview> {
  Timer? _timer;
  int _frame = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) setState(() => _frame++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String url = '${ref.watch(mediaServerRemoteDataSourceProvider).tvSnapshotUrl}?f=$_frame';
    final RadioNow? radio = ref.watch(radioNowProvider).value;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Colors.black),
                Image.network(
                  url,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stack) => const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.videocam_off_outlined, color: _muted),
                        SizedBox(height: 4),
                        Text('No picture from the channel', style: TextStyle(color: _muted)),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      'AWAKEN TV',
                      style: text.labelSmall?.copyWith(color: _ink, fontWeight: FontWeight.w800, letterSpacing: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs),
            child: Text(
              widget.tvNow == null
                  ? 'TV: filler (nothing scheduled now)'
                  : 'TV: ${widget.tvNow!.title}, until ${hhmm(widget.tvNow!.airedEndMinute)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium?.copyWith(color: _ink, fontWeight: FontWeight.w700),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
            child: Row(
              children: [
                Icon(Icons.radio, size: 16, color: (radio?.kind.isLive ?? false) ? _live : _muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    radio == null || radio.kind == RadioOnAirKind.off
                        ? 'Radio: off air'
                        : 'Radio: ${radio.kind.isLive ? 'LIVE · ' : ''}${radio.title.isEmpty ? 'Awaken Radio' : radio.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: _muted),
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

/// The files that can be scheduled, each with its length, ready to drag:
/// TV programmes and filler, or radio tracks plus a live slot.
class _Library extends ConsumerStatefulWidget {
  const _Library();

  @override
  ConsumerState<_Library> createState() => _LibraryState();
}

class _LibraryState extends ConsumerState<_Library> {
  GuideChannel _channel = GuideChannel.tv;
  String _query = '';

  Future<void> _upload() async {
    final List<XFile> picked = await openFiles(
      acceptedTypeGroups: [_channel == GuideChannel.tv ? _tvFiles : _radioFiles],
    );
    if (picked.isEmpty || !mounted) return;
    startMediaUploads(context, ref, picked, contentType: _channel == GuideChannel.tv ? 'other' : 'radio_track');
  }

  bool _belongs(MediaServerItem item) => _channel == GuideChannel.tv
      ? const {'other', 'tv_filler', 'sermon', 'message'}.contains(item.contentType)
      : item.contentType == 'radio_track';

  @override
  Widget build(BuildContext context) {
    refreshLibraryOnUploads(ref);
    final TextTheme text = Theme.of(context).textTheme;
    final List<MediaServerItem> items = (ref.watch(mediaServerItemsProvider).value ?? const [])
        .where(_belongs)
        .where((i) => _query.isEmpty || i.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return _Panel(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SegmentedButton<GuideChannel>(
                  segments: const [
                    ButtonSegment(value: GuideChannel.tv, label: Text('TV')),
                    ButtonSegment(value: GuideChannel.radio, label: Text('Radio')),
                  ],
                  selected: {_channel},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() => _channel = s.first),
                ),
              ),
              IconButton(
                tooltip: _channel == GuideChannel.tv ? 'Upload TV programmes' : 'Upload radio audio',
                icon: const Icon(Icons.upload_outlined),
                onPressed: _upload,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 18), hintText: 'Search the library'),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_channel == GuideChannel.radio)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Draggable<_Drag>(
                data: const _LiveSlotDrag(),
                dragAnchorStrategy: pointerDragAnchorStrategy,
                feedback: const _DragFeedback(title: 'Live slot', lengthMinutes: 60, ppm: 4),
                child: const _LibraryTile(
                  icon: Icons.mic,
                  iconColor: _live,
                  title: 'Live slot',
                  subtitle: 'A presenter or the service, for members’ programme',
                  length: '1 h',
                ),
              ),
            ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      _query.isEmpty ? 'No files yet. Upload with the button above.' : 'Nothing matches "$_query".',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(color: _muted),
                    ),
                  )
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.xs),
                    itemBuilder: (context, index) {
                      final MediaServerItem item = items[index];
                      final int? seconds = item.durationSeconds;
                      final String length = seconds == null
                          ? (item.isReady ? '–' : '…')
                          : '${seconds ~/ 3600 > 0 ? '${seconds ~/ 3600}:' : ''}${((seconds % 3600) ~/ 60).toString().padLeft(seconds >= 3600 ? 2 : 1, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
                      final Widget tile = _LibraryTile(
                        icon: _channel == GuideChannel.radio
                            ? Icons.graphic_eq
                            : (item.isFiller ? Icons.loop : Icons.movie_outlined),
                        title: item.title,
                        subtitle: !item.isReady
                            ? 'Still processing'
                            : (_channel == GuideChannel.tv
                                  ? (mediaTypeLabels[item.contentType] ?? item.contentType)
                                  : 'Radio track'),
                        length: length,
                        trailing: MediaItemActions(item: item),
                      );
                      if (!item.isReady) return Opacity(opacity: 0.5, child: tile);
                      return Draggable<_Drag>(
                        data: _FileDrag(item, _channel),
                        dragAnchorStrategy: pointerDragAnchorStrategy,
                        feedback: _DragFeedback(
                          title: item.title,
                          lengthMinutes: seconds == null ? unknownLengthMinutes : (seconds / 60).ceil(),
                          ppm: 4,
                        ),
                        child: MouseRegion(cursor: SystemMouseCursors.grab, child: tile),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _LibraryTile extends StatelessWidget {
  const _LibraryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.length,
    this.iconColor,
    this.trailing,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final String length;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.xs, AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.studioRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          Icon(Icons.drag_indicator, size: 16, color: _muted.withValues(alpha: 0.6)),
          const SizedBox(width: AppSpacing.xs),
          Icon(icon, size: 18, color: iconColor ?? _muted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(color: _ink, fontWeight: FontWeight.w700),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: _muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            length,
            style: text.titleSmall?.copyWith(color: _ink, fontWeight: FontWeight.w800, fontFeatures: _tabular),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
