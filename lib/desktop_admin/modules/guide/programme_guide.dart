import 'dart:async';
import 'dart:math' as math;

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
// guide reads, with the day's running order beneath. On TV, videos uploaded
// into a section join the playlist, which fills every free minute by itself;
// fixed-time programmes are dragged from the library onto a channel; every block is exactly as long as its file, and
// nothing ever overlaps. A dark control-room panel, compact so a whole
// evening fits on screen.

const List<String> _weekdayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
const List<String> _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

/// Pixels per minute at each zoom step.
const List<double> _zooms = [0.5, 1, 2, 4, 8, 16, 32, 64];

const double _rulerHeight = 26;
const double _labelWidth = 144;

/// Where the pointer holds a dragged programme: this far in from its start.
const double _grip = 14;

const Color _ink = AppColors.studioInk;
const Color _muted = AppColors.studioMuted;
const Color _line = AppColors.studioLine;
const Color _onAir = AppColors.railAccent;
const Color _live = AppColors.tallyProgram;

const TextStyle _small = TextStyle(fontSize: 12, height: 1.2, color: _ink);
const TextStyle _tiny = TextStyle(fontSize: 11, height: 1.2, color: _muted, fontFeatures: _tabular);

const XTypeGroup _tvFiles = XTypeGroup(
  label: 'video or audio',
  extensions: ['mp4', 'mov', 'm4v', 'mkv', 'webm', 'mp3', 'm4a', 'wav', 'aac'],
);
const XTypeGroup _radioFiles = XTypeGroup(label: 'audio', extensions: ['mp3', 'm4a', 'wav', 'aac', 'ogg', 'flac']);

/// What's being dragged onto the timeline.
sealed class _Drag {
  const _Drag();
  GuideChannel get channel;
  int get lengthSeconds;
  String get title;
}

class _FileDrag extends _Drag {
  const _FileDrag(this.item, this.channel);
  final MediaServerItem item;
  @override
  final GuideChannel channel;
  @override
  int get lengthSeconds => (item.durationSeconds ?? unknownLengthSeconds).clamp(1, secondsPerDay);
  @override
  String get title => item.title;
}

class _LiveSlotDrag extends _Drag {
  const _LiveSlotDrag();
  @override
  GuideChannel get channel => GuideChannel.radio;
  @override
  int get lengthSeconds => 3600;
  @override
  String get title => 'Live slot';
}

class _MoveDrag extends _Drag {
  const _MoveDrag(this.block);
  final GuideBlock block;
  @override
  GuideChannel get channel => block.channel;
  @override
  int get lengthSeconds => block.lengthSeconds;
  @override
  String get title => block.title;
}

/// What the preview shows: a programme or library file, or (null) the TV channel.
typedef _Picked = ({String title, String? mediaItemId, int? lengthSeconds, bool audio});

typedef _Ghost = ({GuideChannel channel, int start, int length, String title, bool fits});

String _errorMessage(Object error) {
  if (error is DioException) {
    final Object? data = error.response?.data;
    if (data is Map && data['error'] is String) return data['error'] as String;
    if (error.response?.statusCode == 401) return "The media server refused this build's upload token.";
    if (error.response == null) return "Couldn't reach the media server.";
  }
  return 'Something went wrong. Please try again.';
}

String _dayTitle(DateTime day, int offset) {
  final String date = '${_weekdayNames[day.weekday % 7]} ${day.day} ${_monthNames[day.month - 1]}';
  return switch (offset) {
    0 => 'Today · $date',
    1 => 'Tomorrow · $date',
    _ => date,
  };
}

/// The zoom at which the day's shorter programmes (most of the content is
/// songs and clips of a few minutes) are about 110 px wide, so their names
/// and lengths can be read.
int _fittingZoom(Iterable<GuideBlock> blocks) {
  final List<int> lengths = blocks.where((b) => b.lengthKnown).map((b) => b.lengthSeconds).toList()..sort();
  if (lengths.isEmpty) return 3;
  final double short = lengths[(lengths.length / 4).floor()] / 60;
  final double want = 110 / math.max(short, 0.5);
  int best = 0;
  for (int i = 0; i < _zooms.length; i++) {
    if ((_zooms[i] - want).abs() < (_zooms[best] - want).abs()) best = i;
  }
  return best;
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
  int? _zoom; // chosen to fit the content once it loads
  bool _weekly = true;
  String? _selectedId;
  _Picked? _picked;
  bool _scrolledToNow = false;
  _Ghost? _ghost;
  ({String id, int length})? _resizing;

  DateTime get _now => (widget.now ?? DateTime.now)();
  double get _ppm => _zooms[_zoom ?? 3];
  double get _pps => _ppm / 60;
  DateTime get _day => DateUtils.dateOnly(_now).add(Duration(days: _dayOffset));
  int get _nowSecond => _now.hour * 3600 + _now.minute * 60 + _now.second;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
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

  void _scrollTo(int second) {
    if (!_scroll.hasClients) return;
    final double view = _scroll.position.viewportDimension;
    _scroll.jumpTo((second * _pps - view / 3).clamp(0, _scroll.position.maxScrollExtent));
  }

  void _setZoom(int index) {
    if (!_scroll.hasClients) return setState(() => _zoom = index);
    final double view = _scroll.position.viewportDimension;
    final double centre = (_scroll.offset + view / 2) / _pps;
    setState(() => _zoom = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo((centre * _pps - view / 2).clamp(0, _scroll.position.maxScrollExtent));
      }
    });
  }

  void _refresh() => ref
    ..invalidate(tvScheduleProvider)
    ..invalidate(radioScheduleProvider)
    ..invalidate(radioNowProvider)
    // Programmes push the playlist around, so its plan changes with them.
    ..invalidate(tvPlanProvider);

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    try {
      await action();
      _refresh();
      if (done != null && mounted) showAdminDesktopToast(context, done);
    } on Object catch (error) {
      if (mounted) showAdminDesktopToast(context, _errorMessage(error), isError: true);
    }
  }

  ({int? dayOfWeek, String? airDate}) get _when =>
      _weekly ? (dayOfWeek: _day.weekday % 7, airDate: null) : (dayOfWeek: null, airDate: ymd(_day));

  String get _repeatWords => _weekly ? 'every ${_weekdayNames[_day.weekday % 7]}' : 'on ${_dayTitle(_day, 9)}';

  Future<void> _drop(_Drag drag, int start) async {
    final datasource = ref.read(mediaServerRemoteDataSourceProvider);
    final String time = hhmmss(start);
    final ({int? dayOfWeek, String? airDate}) when = _when;
    switch (drag) {
      case _MoveDrag(:final block):
        if (block.startSecond == start) return;
        await _run(
          () => block.channel == GuideChannel.tv
              ? datasource.moveTvScheduleEntry(block.id, startTime: time)
              : datasource.moveRadioScheduleEntry(block.id, startTime: time),
          done: 'Moved "${block.title}" to ${clockTime(start)}',
        );
      case _FileDrag(:final item, :final channel):
        await _run(() async {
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
        }, done: '"${item.title}" airs at ${clockTime(start)} $_repeatWords');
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
          done: '"$title" is live at ${clockTime(start)} $_repeatWords',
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
              helperText: 'One hour; drag its right edge to change that.',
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
      title: 'Take "${block.title}" off ${block.channel.label}?',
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
    if (mounted) {
      setState(() {
        _selectedId = null;
        _picked = null;
      });
    }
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

  Future<void> _resizeDone(GuideBlock block, int seconds) async {
    setState(() => _resizing = null);
    final int minutes = (seconds / 300).round() * 5;
    if (minutes * 60 == block.lengthSeconds || minutes < 5) return;
    await _run(
      () => ref.read(mediaServerRemoteDataSourceProvider).moveRadioScheduleEntry(block.id, durationMinutes: minutes),
      done: '"${block.title}" is now ${duration(minutes * 60)} long',
    );
  }

  void _select(GuideBlock? b) {
    _focus.requestFocus();
    setState(() {
      _selectedId = b?.id;
      _picked = b == null
          ? null
          : (
              title: b.title,
              mediaItemId: b.mediaItemId,
              lengthSeconds: b.lengthKnown ? b.lengthSeconds : null,
              audio: b.channel == GuideChannel.radio,
            );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!(widget.mediaServerConfigured ?? Env.isMediaServerConfigured)) {
      return const Center(child: Text('The media server is not configured for this build (MEDIA_SERVER_BASE_URL).'));
    }
    final asyncTv = ref.watch(tvScheduleProvider);
    final List<TvScheduleEntry> tvEntries = asyncTv.value ?? const [];
    final List<RadioScheduleEntry> radioEntries = ref.watch(radioScheduleProvider).value ?? const [];
    final Map<GuideChannel, List<GuideBlock>> blocks = {
      for (final GuideChannel c in GuideChannel.values) c: blocksForDay(_day, c, tv: tvEntries, radio: radioEntries),
    };
    final List<GuideBlock> all = blocks.values.expand((b) => b).toList();
    final List<GuideBlock> playlist = playlistBlocksForDay(_day, ref.watch(tvPlanProvider(_day)).value ?? const []);
    if (_zoom == null && asyncTv.hasValue) _zoom = _fittingZoom(all);
    final GuideBlock? selected = [...all, ...playlist].where((b) => b.id == _selectedId).firstOrNull;
    final int? nowSecond = _dayOffset == 0 ? _nowSecond : null;
    if (!_scrolledToNow && asyncTv.hasValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrolledToNow || !mounted) return;
        _scrolledToNow = true;
        _scrollTo(nowSecond ?? (all.isEmpty ? 8 * 3600 : all.first.startSecond.clamp(0, secondsPerDay)));
      });
    }

    return Theme(
      data: controlRoomTheme(Theme.of(context)),
      child: Builder(
        builder: (context) => Focus(
          focusNode: _focus,
          autofocus: true,
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent &&
                selected != null &&
                !selected.playlist &&
                (event.logicalKey == LogicalKeyboardKey.delete || event.logicalKey == LogicalKeyboardKey.backspace)) {
              unawaited(_remove(selected));
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: ColoredBox(
            color: AppColors.studioGround,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool wide = constraints.maxWidth >= 1100;
                final double side = wide ? (constraints.maxWidth * 0.22).clamp(260, 340) : 0;
                final Widget main = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Toolbar(
                      title: _dayTitle(_day, _dayOffset),
                      dayOffset: _dayOffset,
                      weekly: _weekly,
                      weekdayName: _weekdayNames[_day.weekday % 7],
                      zoom: _zoom ?? 3,
                      onDay: (i) => setState(() {
                        _dayOffset = i;
                        _selectedId = null;
                        _picked = null;
                      }),
                      onWeekly: (v) => setState(() => _weekly = v),
                      onZoom: _setZoom,
                      onNow: () {
                        setState(() => _dayOffset = 0);
                        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(_nowSecond));
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _Timeline(
                      scroll: _scroll,
                      pps: _pps,
                      ppm: _ppm,
                      blocks: blocks,
                      playlist: playlist,
                      nowSecond: nowSecond,
                      selectedId: _selectedId,
                      ghost: _ghost,
                      resizing: _resizing,
                      onSelect: _select,
                      onHover: (g) => setState(() => _ghost = g),
                      onDrop: (drag, start) {
                        setState(() => _ghost = null);
                        if (start == null) {
                          showAdminDesktopToast(context, 'It doesn’t fit before midnight on this day.', isError: true);
                          return;
                        }
                        unawaited(_drop(drag, start));
                      },
                      onResize: (b, length) => setState(() => _resizing = (id: b.id, length: length)),
                      onResizeEnd: _resizeDone,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _DetailBar(
                      block: selected,
                      onRemove: selected == null || selected.playlist ? null : () => _remove(selected),
                      onMoveToDay: selected == null || !selected.weekly ? null : (d) => _moveToDay(selected, d),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Expanded(
                      child: _RunningOrder(
                        key: ValueKey(_dayOffset),
                        blocks: [...all, ...playlist],
                        nowSecond: nowSecond,
                        selectedId: _selectedId,
                        onSelect: (b) {
                          _select(b);
                          _scrollTo(b.startSecond);
                        },
                      ),
                    ),
                  ],
                );
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: main),
                            const SizedBox(width: AppSpacing.sm),
                            SizedBox(
                              width: side,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _Preview(
                                    picked: _picked,
                                    tvNow: nowSecond == null
                                        ? null
                                        : [
                                            ...blocks[GuideChannel.tv]!,
                                            ...playlist,
                                          ].where((b) => b.isOnAirAt(nowSecond)).firstOrNull,
                                    onBackToLive: _picked == null
                                        ? null
                                        : () => setState(() {
                                            _picked = null;
                                            _selectedId = null;
                                          }),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Expanded(
                                    child: _Library(
                                      ppm: _ppm,
                                      onPick: (item) => setState(() {
                                        _selectedId = null;
                                        _picked = (
                                          title: item.title,
                                          mediaItemId: item.id,
                                          lengthSeconds: item.durationSeconds,
                                          audio: item.contentType == 'radio_track' || item.contentType == 'jingle',
                                        );
                                      }),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(flex: 3, child: main),
                            const SizedBox(height: AppSpacing.sm),
                            Expanded(
                              flex: 2,
                              child: _Library(ppm: _ppm, onPick: (_) {}),
                            ),
                          ],
                        ),
                );
              },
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
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: _line),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Padding(padding: padding, child: child),
    ),
  );
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.title,
    required this.dayOffset,
    required this.weekly,
    required this.weekdayName,
    required this.zoom,
    required this.onDay,
    required this.onWeekly,
    required this.onZoom,
    required this.onNow,
  });

  final String title;
  final int dayOffset;
  final bool weekly;
  final String weekdayName;
  final int zoom;
  final ValueChanged<int> onDay;
  final ValueChanged<bool> onWeekly;
  final ValueChanged<int> onZoom;
  final VoidCallback onNow;

  @override
  Widget build(BuildContext context) {
    const ButtonStyle compact = ButtonStyle(
      visualDensity: VisualDensity.compact,
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
      minimumSize: WidgetStatePropertyAll(Size(0, 32)),
    );
    final double perHour = 60 * _zooms[zoom];
    return SizedBox(
      height: 34,
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous day',
            visualDensity: VisualDensity.compact,
            onPressed: dayOffset > 0 ? () => onDay(dayOffset - 1) : null,
            icon: const Icon(Icons.chevron_left, size: 20),
          ),
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _ink),
            ),
          ),
          IconButton(
            tooltip: 'Next day',
            visualDensity: VisualDensity.compact,
            onPressed: dayOffset < 13 ? () => onDay(dayOffset + 1) : null,
            icon: const Icon(Icons.chevron_right, size: 20),
          ),
          const SizedBox(width: AppSpacing.xs),
          OutlinedButton(
            style: compact,
            onPressed: onNow,
            child: const Text('Now', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
          const Spacer(),
          PopupMenuButton<bool>(
            tooltip: 'What a file dropped on the guide does',
            initialValue: weekly,
            onSelected: onWeekly,
            itemBuilder: (context) => [
              PopupMenuItem(value: true, child: Text('Repeats every $weekdayName')),
              const PopupMenuItem(value: false, child: Text('This date only')),
            ],
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                border: Border.all(color: _line),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.event_repeat, size: 16, color: _muted),
                  const SizedBox(width: 6),
                  Text(weekly ? 'Drops repeat every $weekdayName' : 'Drops: this date only', style: _small),
                  const Icon(Icons.arrow_drop_down, size: 18, color: _muted),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Tooltip(
            message: '1 hour = ${perHour.round()} px',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Zoom out',
                  visualDensity: VisualDensity.compact,
                  onPressed: zoom > 0 ? () => onZoom(zoom - 1) : null,
                  icon: const Icon(Icons.remove, size: 18),
                ),
                const Icon(Icons.zoom_in, size: 16, color: _muted),
                IconButton(
                  tooltip: 'Zoom in',
                  visualDensity: VisualDensity.compact,
                  onPressed: zoom < _zooms.length - 1 ? () => onZoom(zoom + 1) : null,
                  icon: const Icon(Icons.add, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Channel labels on the left; the ruler and channel rows scroll sideways
/// together through the 24 hours.
class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.scroll,
    required this.pps,
    required this.ppm,
    required this.blocks,
    required this.playlist,
    required this.nowSecond,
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
  final double pps;
  final double ppm;
  final Map<GuideChannel, List<GuideBlock>> blocks;

  /// The TV playlist's airings, drawn in the TV row's free time.
  final List<GuideBlock> playlist;
  final int? nowSecond;
  final String? selectedId;
  final _Ghost? ghost;
  final ({String id, int length})? resizing;
  final ValueChanged<GuideBlock?> onSelect;
  final ValueChanged<_Ghost?> onHover;
  final void Function(_Drag drag, int? start) onDrop;
  final void Function(GuideBlock block, int length) onResize;
  final void Function(GuideBlock block, int length) onResizeEnd;

  static const double rowHeight = 52;

  @override
  Widget build(BuildContext context) {
    final double width = secondsPerDay * pps;
    final double height = _rulerHeight + GuideChannel.values.length * (rowHeight + 1) + 10;
    return _Panel(
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: _labelWidth,
              decoration: const BoxDecoration(
                border: Border(right: BorderSide(color: _line)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: _rulerHeight),
                  for (final GuideChannel c in GuideChannel.values)
                    Container(
                      height: rowHeight + 1,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: _line)),
                      ),
                      child: Row(
                        children: [
                          Text(c.number, style: _tiny.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              c.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _small.copyWith(fontSize: 13, fontWeight: FontWeight.w700),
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
                              _ChannelRow(
                                channel: c,
                                height: rowHeight,
                                pps: pps,
                                blocks: blocks[c]!,
                                fill: c == GuideChannel.tv ? playlist : const [],
                                nowSecond: nowSecond,
                                selectedId: selectedId,
                                ghost: ghost?.channel == c ? ghost : null,
                                resizing: resizing,
                                onSelect: onSelect,
                                onHover: onHover,
                                onDrop: onDrop,
                                onResize: onResize,
                                onResizeEnd: onResizeEnd,
                              ),
                          ],
                        ),
                        if (nowSecond != null) ...[
                          Positioned(
                            left: nowSecond! * pps - 1,
                            top: _rulerHeight - 4,
                            bottom: 0,
                            child: IgnorePointer(child: Container(width: 2, color: _live)),
                          ),
                          Positioned(
                            left: nowSecond! * pps - 20,
                            top: 3,
                            child: IgnorePointer(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(color: _live, borderRadius: BorderRadius.circular(3)),
                                child: Text(
                                  hhmm(nowSecond!),
                                  style: _tiny.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Time marks across the top; their spacing follows the zoom so labels never crowd.
class _Ruler extends StatelessWidget {
  const _Ruler({required this.ppm});

  final double ppm;

  @override
  Widget build(BuildContext context) {
    // A label every N minutes, at least ~70 px apart.
    final int labelEvery = [1, 2, 5, 10, 15, 30, 60, 120, 180].firstWhere((m) => m * ppm >= 70, orElse: () => 240);
    final int tickEvery = [1, 5, 10, 15, 30, 60].firstWhere((m) => m * ppm >= 12, orElse: () => 60);
    return SizedBox(
      height: _rulerHeight,
      child: Stack(
        children: [
          for (int m = 0; m < 24 * 60; m += tickEvery)
            Positioned(
              left: m * ppm,
              top: m % labelEvery == 0 ? 16 : 20,
              bottom: 0,
              child: Container(width: 1, color: m % labelEvery == 0 ? _muted : _line),
            ),
          for (int m = 0; m < 24 * 60; m += labelEvery)
            Positioned(
              left: m * ppm + 4,
              top: 3,
              child: Text(hhmm(m * 60), style: _tiny),
            ),
        ],
      ),
    );
  }
}

class _ChannelRow extends StatefulWidget {
  const _ChannelRow({
    required this.channel,
    required this.height,
    required this.pps,
    required this.blocks,
    required this.fill,
    required this.nowSecond,
    required this.selectedId,
    required this.ghost,
    required this.resizing,
    required this.onSelect,
    required this.onHover,
    required this.onDrop,
    required this.onResize,
    required this.onResizeEnd,
  });

  final GuideChannel channel;
  final double height;
  final double pps;
  final List<GuideBlock> blocks;

  /// Playlist airings beneath the clock-time blocks: drawn, selectable, but
  /// never moved, and never in a drop's way.
  final List<GuideBlock> fill;
  final int? nowSecond;
  final String? selectedId;
  final _Ghost? ghost;
  final ({String id, int length})? resizing;
  final ValueChanged<GuideBlock?> onSelect;
  final ValueChanged<_Ghost?> onHover;
  final void Function(_Drag drag, int? start) onDrop;
  final void Function(GuideBlock block, int length) onResize;
  final void Function(GuideBlock block, int length) onResizeEnd;

  @override
  State<_ChannelRow> createState() => _ChannelRowState();
}

class _ChannelRowState extends State<_ChannelRow> {
  final GlobalKey _key = GlobalKey();

  /// Where a drag held at [global] would land, never on top of anything.
  int? _startFor(_Drag drag, Offset global) {
    final RenderBox box = _key.currentContext!.findRenderObject()! as RenderBox;
    final double x = box.globalToLocal(global).dx - _grip;
    return placeStart(
      (x / widget.pps).round(),
      drag.lengthSeconds,
      widget.blocks,
      ignoreId: drag is _MoveDrag ? drag.block.id : null,
      // Joining a neighbour within ~16 px, whatever the zoom.
      magnetSeconds: (16 / widget.pps).round().clamp(10, 1800),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String gapLabel = widget.channel == GuideChannel.tv ? 'the playlist' : 'the rotation';
    return DragTarget<_Drag>(
      onWillAcceptWithDetails: (details) => details.data.channel == widget.channel,
      onMove: (details) {
        if (details.data.channel != widget.channel) return;
        final int? start = _startFor(details.data, details.offset);
        widget.onHover((
          channel: widget.channel,
          start: start ?? 0,
          length: details.data.lengthSeconds,
          title: details.data.title,
          fits: start != null,
        ));
      },
      onLeave: (_) => widget.onHover(null),
      onAcceptWithDetails: (details) => widget.onDrop(details.data, _startFor(details.data, details.offset)),
      builder: (context, candidates, rejected) {
        final bool wanted = candidates.isNotEmpty;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          // A click in free time selects the playlist video airing there, if any.
          onTapUp: (details) {
            final double second = details.localPosition.dx / widget.pps;
            widget.onSelect(
              widget.fill.where((b) => b.startSecond <= second && second < b.endSecond).firstOrNull,
            );
          },
          child: Container(
            key: _key,
            height: widget.height + 1,
            decoration: BoxDecoration(
              color: wanted ? _onAir.withValues(alpha: 0.05) : null,
              border: Border(top: BorderSide(color: rejected.isNotEmpty ? _live : _line)),
            ),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                if (widget.blocks.isEmpty && widget.fill.isEmpty && !wanted)
                  Positioned(
                    left: 12,
                    top: 0,
                    bottom: 0,
                    child: Center(child: Text('Nothing scheduled: $gapLabel plays all day', style: _tiny)),
                  ),
                if (widget.fill.isNotEmpty)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _PlaylistPainter(
                          blocks: widget.fill,
                          pps: widget.pps,
                          nowSecond: widget.nowSecond,
                          selectedId: widget.selectedId,
                          fontFamily: DefaultTextStyle.of(context).style.fontFamily,
                        ),
                      ),
                    ),
                  ),
                for (final GuideBlock b in widget.blocks) _block(b),
                if (widget.ghost case final g?)
                  Positioned(
                    left: g.start * widget.pps,
                    width: math.max(g.length * widget.pps, 4),
                    top: 4,
                    bottom: 4,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: (g.fits ? _onAir : _live).withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: g.fits ? _onAir : _live, width: 1.5),
                        ),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          g.fits ? '${clockTime(g.start)}–${clockTime(g.start + g.length)}' : 'Doesn’t fit today',
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: _tiny.copyWith(color: g.fits ? _onAir : _live, fontWeight: FontWeight.w800),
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

  Widget _block(GuideBlock b) {
    final int length = widget.resizing?.id == b.id ? widget.resizing!.length : b.lengthSeconds;
    final GuideBlock shown = length == b.lengthSeconds ? b : b.copyWith(lengthSeconds: length);
    final bool onAir = widget.nowSecond != null && shown.isOnAirAt(widget.nowSecond!);
    final double width = math.max((shown.airedEndSecond - shown.startSecond) * widget.pps, 3);
    final Widget tile = _BlockTile(block: shown, onAir: onAir, selected: widget.selectedId == b.id, width: width);
    return Positioned(
      left: shown.startSecond * widget.pps,
      width: width,
      top: 4,
      bottom: 4,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Draggable<_Drag>(
              data: _MoveDrag(b),
              dragAnchorStrategy: pointerDragAnchorStrategy,
              feedback: _DragFeedback(title: b.title, lengthSeconds: b.lengthSeconds, pps: widget.pps),
              childWhenDragging: Opacity(opacity: 0.25, child: tile),
              child: MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: GestureDetector(onTap: () => widget.onSelect(b), child: tile),
              ),
            ),
          ),
          if (b.isLive)
            Positioned(
              right: -3,
              top: 0,
              bottom: 0,
              width: 8,
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeColumn,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (d) {
                    final int current = widget.resizing?.id == b.id ? widget.resizing!.length : b.lengthSeconds;
                    widget.onResize(b, (current + d.delta.dx / widget.pps).round().clamp(300, 12 * 3600));
                  },
                  onHorizontalDragEnd: (_) =>
                      widget.onResizeEnd(b, widget.resizing?.id == b.id ? widget.resizing!.length : b.lengthSeconds),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The playlist on the TV row, painted rather than built: a day can hold
/// thousands of short videos. Quieter than clock-time programmes (inset, a
/// muted fill, a thin leading edge), with the title, and the section once
/// there's room.
class _PlaylistPainter extends CustomPainter {
  _PlaylistPainter({
    required this.blocks,
    required this.pps,
    required this.nowSecond,
    required this.selectedId,
    required this.fontFamily,
  });

  final List<GuideBlock> blocks;
  final double pps;
  final int? nowSecond;
  final String? selectedId;

  /// Painted text doesn't inherit the app's font, so it's passed in.
  final String? fontFamily;

  static const double _inset = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint fill = Paint()..color = _muted.withValues(alpha: 0.10);
    final Paint onAirFill = Paint()..color = _onAir.withValues(alpha: 0.14);
    final Paint edge = Paint()..color = _muted.withValues(alpha: 0.45);
    final Paint onAirEdge = Paint()..color = _onAir;
    final Paint outline = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const double top = _inset;
    final double height = size.height - 2 * _inset;
    for (final GuideBlock b in blocks) {
      final double left = b.startSecond * pps;
      final double width = (b.endSecond - b.startSecond) * pps;
      if (width < 0.5 || left + width < 0 || left > size.width) continue;
      final bool onAir = nowSecond != null && b.isOnAirAt(nowSecond!);
      // A hairline gap between back-to-back videos so each reads as its own.
      final Rect rect = Rect.fromLTWH(left, top, math.max(width - (width > 4 ? 1 : 0), 0.5), height);
      canvas.drawRect(rect, onAir ? onAirFill : fill);
      if (width >= 3) canvas.drawRect(Rect.fromLTWH(left, top, 2, height), onAir ? onAirEdge : edge);
      if (b.id == selectedId) canvas.drawRect(rect.deflate(0.75), outline);
      if (width < 44) continue;
      canvas
        ..save()
        ..clipRect(rect.deflate(1));
      final TextPainter title = TextPainter(
        text: TextSpan(
          text: b.title,
          style: _tiny.copyWith(
            fontFamily: fontFamily,
            color: onAir ? _onAir : _ink.withValues(alpha: 0.8),
            fontWeight: FontWeight.w600,
          ),
        ),
        maxLines: 1,
        ellipsis: '…',
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: width - 10);
      final bool twoLines = width >= 110 && b.sectionName != null;
      final double y = twoLines ? top + (height - 2 * title.height) / 2 : top + (height - title.height) / 2;
      title.paint(canvas, Offset(left + 6, y));
      if (twoLines) {
        (TextPainter(
          text: TextSpan(
            text: b.sectionName,
            style: _tiny.copyWith(fontFamily: fontFamily),
          ),
          maxLines: 1,
          ellipsis: '…',
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: width - 10)).paint(canvas, Offset(left + 6, y + title.height));
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PlaylistPainter old) =>
      old.blocks != blocks ||
      old.pps != pps ||
      old.nowSecond != nowSecond ||
      old.selectedId != selectedId ||
      old.fontFamily != fontFamily;
}

/// A programme on the timeline: name, then times and length when there's room.
class _BlockTile extends StatelessWidget {
  const _BlockTile({required this.block, required this.onAir, required this.selected, required this.width});

  final GuideBlock block;
  final bool onAir;
  final bool selected;
  final double width;

  @override
  Widget build(BuildContext context) {
    final Color accent = block.isLive ? _live : _onAir;
    final Color fill = onAir
        ? accent.withValues(alpha: 0.22)
        : (block.isLive ? _live.withValues(alpha: 0.14) : AppColors.studioRaised);
    final Color edge = selected ? _ink : (onAir ? accent : (block.isLive ? _live.withValues(alpha: 0.55) : _line));
    final String times = '${clockTime(block.startSecond)}–${clockTime(block.airedEndSecond)}';
    final String length = block.lengthKnown ? duration(block.lengthSeconds) : 'length unknown';
    return Tooltip(
      message: [
        block.title,
        '$times  ($length)',
        if (block.cutAtSecond != null) 'Cut off at ${clockTime(block.cutAtSecond!)} by the next programme',
      ].join('\n'),
      waitDuration: const Duration(milliseconds: 400),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: width < 40 ? 2 : 6),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: edge, width: onAir || selected ? 1.5 : 1),
        ),
        child: width < 28
            ? null
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    block.isLive ? '● ${block.title}' : block.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _small.copyWith(
                      color: block.isLive ? (onAir ? _live : _ink) : (onAir ? _onAir : _ink),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (width >= 70)
                    Text(
                      width >= 150 ? '$times · $length' : length,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _tiny.copyWith(color: onAir ? accent : _muted),
                    ),
                ],
              ),
      ),
    );
  }
}

/// What follows the pointer while dragging: the programme at its real length
/// at the current zoom, held [_grip] px in from its start.
class _DragFeedback extends StatelessWidget {
  const _DragFeedback({required this.title, required this.lengthSeconds, required this.pps});

  final String title;
  final int lengthSeconds;
  final double pps;

  @override
  Widget build(BuildContext context) {
    final double width = math.max(lengthSeconds * pps, 6);
    return Material(
      color: Colors.transparent,
      child: Transform.translate(
        offset: const Offset(-_grip, -22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 44,
              width: math.min(width, 2400),
              decoration: BoxDecoration(
                color: _onAir.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: _onAir, width: 1.5),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.studioGround, borderRadius: BorderRadius.circular(3)),
              child: Text('$title · ${duration(lengthSeconds)}', style: _small.copyWith(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

/// The selected programme: its name, exact times and length, how it repeats.
class _DetailBar extends StatelessWidget {
  const _DetailBar({required this.block, this.onRemove, this.onMoveToDay});

  final GuideBlock? block;
  final VoidCallback? onRemove;
  final ValueChanged<int>? onMoveToDay;

  @override
  Widget build(BuildContext context) {
    final GuideBlock? b = block;
    return _Panel(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: SizedBox(
        height: 44,
        child: b == null
            ? const Row(
                children: [
                  Icon(Icons.touch_app_outlined, size: 16, color: _muted),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Videos uploaded into a section join the TV playlist, which fills the free time by itself. '
                      'Drag a fixed-time programme onto a channel to air it at a set time; click anything to see it here.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _tiny,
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
                          style: _small.copyWith(fontSize: 14, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          [
                            b.channel.label,
                            if (b.playlist)
                              'Playlist${b.sectionName == null ? '' : ' · ${b.sectionName}'} · plays in its turn; reorder it in the library'
                            else
                              b.weekly ? 'every ${_weekdayNames[b.dayOfWeek ?? 0]}' : 'once, ${b.airDate}',
                            if (b.isLive) 'live slot · drag its right edge to resize',
                            if (b.cutAtSecond != null) 'cut off by the next programme',
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _tiny,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${clockTime(b.startSecond)} – ${clockTime(b.airedEndSecond)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: _onAir,
                      fontFeatures: _tabular,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(b.lengthKnown ? duration(b.lengthSeconds) : '', style: _tiny),
                  const SizedBox(width: AppSpacing.md),
                  if (onMoveToDay != null)
                    PopupMenuButton<int>(
                      tooltip: 'Move to another day',
                      onSelected: onMoveToDay,
                      itemBuilder: (context) => [
                        for (int d = 0; d < 7; d++)
                          if (d != b.dayOfWeek) PopupMenuItem(value: d, child: Text('Every ${_weekdayNames[d]}')),
                      ],
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.event_repeat, size: 16, color: _ink),
                            SizedBox(width: 4),
                            Text('Move to…', style: _small),
                          ],
                        ),
                      ),
                    ),
                  if (!b.playlist)
                    TextButton.icon(
                      onPressed: onRemove,
                      style: TextButton.styleFrom(foregroundColor: _live, visualDensity: VisualDensity.compact),
                      icon: const Icon(Icons.event_busy_outlined, size: 16),
                      label: const Text('Take off', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
      ),
    );
  }
}

/// The day's running order, both channels, in time order, like a playout log.
/// Today's opens at what's on air, since the playlist makes the list long.
class _RunningOrder extends StatefulWidget {
  const _RunningOrder({
    required this.blocks,
    required this.nowSecond,
    required this.selectedId,
    required this.onSelect,
    super.key,
  });

  final List<GuideBlock> blocks;
  final int? nowSecond;
  final String? selectedId;
  final ValueChanged<GuideBlock> onSelect;

  static const double rowExtent = 30;

  @override
  State<_RunningOrder> createState() => _RunningOrderState();
}

class _RunningOrderState extends State<_RunningOrder> {
  final ScrollController _scroll = ScrollController();

  /// How many rows there were when it last scrolled to now: the schedule and
  /// the playlist load separately, and each arrival moves the on-air row.
  int _scrolledFor = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToNow(List<GuideBlock> rows) {
    final int? now = widget.nowSecond;
    if (now == null || rows.length == _scrolledFor) return;
    _scrolledFor = rows.length;
    final int index = rows.indexWhere((b) => b.airedEndSecond > now);
    if (index < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(
        (math.max(index - 2, 0) * _RunningOrder.rowExtent).clamp(0, _scroll.position.maxScrollExtent),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<GuideBlock> blocks = widget.blocks;
    final int? nowSecond = widget.nowSecond;
    final String? selectedId = widget.selectedId;
    final ValueChanged<GuideBlock> onSelect = widget.onSelect;
    final List<GuideBlock> rows = blocks.where((b) => b.endSecond > 0).toList()
      ..sort(
        (a, b) =>
            a.startSecond != b.startSecond ? a.startSecond.compareTo(b.startSecond) : a.channel.index - b.channel.index,
      );
    _scrollToNow(rows);
    const TextStyle head = TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _muted, letterSpacing: 0.4);
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _line)),
            ),
            child: const Row(
              children: [
                SizedBox(width: 132, child: Text('TIME', style: head)),
                SizedBox(width: 110, child: Text('CHANNEL', style: head)),
                Expanded(child: Text('PROGRAMME', style: head)),
                SizedBox(
                  width: 72,
                  child: Text('LENGTH', style: head, textAlign: TextAlign.right),
                ),
                SizedBox(
                  width: 170,
                  child: Text('REPEATS', style: head, textAlign: TextAlign.right),
                ),
              ],
            ),
          ),
          Expanded(
            child: rows.isEmpty
                ? const Center(child: Text('Nothing scheduled on this day yet.', style: _tiny))
                : ListView.builder(
                    controller: _scroll,
                    itemCount: rows.length,
                    itemExtent: _RunningOrder.rowExtent,
                    itemBuilder: (context, i) {
                      final GuideBlock b = rows[i];
                      final bool onAir = nowSecond != null && b.isOnAirAt(nowSecond);
                      final Color ink = onAir ? (b.isLive ? _live : _onAir) : _ink;
                      return InkWell(
                        onTap: () => onSelect(b),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          color: b.id == selectedId ? AppColors.studioRaised : null,
                          child: Row(
                            children: [
                              SizedBox(
                                width: 132,
                                child: Text(
                                  '${clockTime(b.startSecond)} – ${clockTime(b.airedEndSecond)}',
                                  style: _small.copyWith(
                                    color: ink,
                                    fontFeatures: _tabular,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 110,
                                child: Text(
                                  b.channel.label,
                                  style: _tiny,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '${b.isLive ? '● LIVE  ' : ''}${b.title}${b.cutAtSecond != null ? '  (cut off)' : ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _small.copyWith(
                                    color: !onAir && b.playlist ? _ink.withValues(alpha: 0.75) : ink,
                                    fontWeight: onAir ? FontWeight.w800 : FontWeight.w500,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 72,
                                child: Text(
                                  b.lengthKnown ? duration(b.lengthSeconds) : '–',
                                  textAlign: TextAlign.right,
                                  style: _small.copyWith(fontFeatures: _tabular),
                                ),
                              ),
                              SizedBox(
                                width: 170,
                                child: Text(
                                  b.playlist
                                      ? 'Playlist · ${b.sectionName ?? 'no section'}'
                                      : (b.weekly
                                            ? 'Every ${_weekdayNames[b.dayOfWeek ?? 0].substring(0, 3)}'
                                            : 'Once'),
                                  textAlign: TextAlign.right,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: _tiny,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// The monitor in the corner: the selected programme or file (a picture from
/// it, or a sound card for audio), else the picture of the programme the
/// schedule has on air. It never grabs frames from the live channel: each
/// file's picture is made once on the server and then served from disk, so
/// the preview costs the server next to nothing and the members' streams
/// keep it to themselves.
class _Preview extends ConsumerStatefulWidget {
  const _Preview({required this.picked, required this.tvNow, this.onBackToLive});

  final _Picked? picked;
  final GuideBlock? tvNow;
  final VoidCallback? onBackToLive;

  @override
  ConsumerState<_Preview> createState() => _PreviewState();
}

class _PreviewState extends ConsumerState<_Preview> {
  Widget _message(IconData icon, String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: _muted, size: 22),
          const SizedBox(height: 4),
          Text(text, textAlign: TextAlign.center, style: _tiny),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final datasource = ref.watch(mediaServerRemoteDataSourceProvider);
    final _Picked? picked = widget.picked;
    final RadioNow? radio = ref.watch(radioNowProvider).value;
    final Widget picture;
    if (picked == null) {
      final String? onAirId = widget.tvNow?.mediaItemId;
      picture = onAirId == null
          ? _message(Icons.loop, 'Filler between programmes')
          : Image.network(
              datasource.thumbnailUrl(onAirId),
              key: ValueKey(onAirId),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (context, error, stack) => _message(Icons.movie_outlined, 'No picture in this file'),
            );
    } else if (picked.audio || picked.mediaItemId == null) {
      picture = _message(Icons.graphic_eq, picked.mediaItemId == null ? 'Live slot' : 'Audio');
    } else {
      picture = Image.network(
        datasource.thumbnailUrl(picked.mediaItemId!),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => _message(Icons.graphic_eq, 'No picture in this file'),
      );
    }
    final String radioLine = radio == null || radio.kind == RadioOnAirKind.off
        ? 'Radio off air'
        : 'Radio: ${radio.kind.isLive ? 'LIVE · ' : ''}${radio.title.isEmpty ? 'Awaken Radio' : radio.title}';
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
                picture,
                Positioned(
                  left: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: picked == null ? _live : Colors.black54,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      picked == null ? 'ON AIR · TV' : 'PREVIEW',
                      style: _tiny.copyWith(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                    ),
                  ),
                ),
                if (widget.onBackToLive != null)
                  Positioned(
                    right: 4,
                    top: 2,
                    child: IconButton(
                      tooltip: 'Back to what’s on air',
                      visualDensity: VisualDensity.compact,
                      onPressed: widget.onBackToLive,
                      icon: const Icon(Icons.close, size: 16, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 6, AppSpacing.sm, 2),
            child: Text(
              picked != null
                  ? picked.title
                  : (widget.tvNow == null ? 'TV: filler (nothing scheduled now)' : 'TV: ${widget.tvNow!.title}'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _small.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.sm, AppSpacing.sm),
            child: Text(
              picked != null
                  ? (picked.lengthSeconds == null
                        ? 'Length not measured yet'
                        : 'Length ${duration(picked.lengthSeconds!)}')
                  : [
                      if (widget.tvNow != null) 'until ${clockTime(widget.tvNow!.airedEndSecond)}',
                      radioLine,
                    ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _tiny,
            ),
          ),
        ],
      ),
    );
  }
}

/// The files that can be scheduled, each with its exact length, ready to drag.
class _Library extends ConsumerStatefulWidget {
  const _Library({required this.ppm, required this.onPick});

  /// The timeline's zoom, so a dragged file shows at its real length.
  final double ppm;
  final ValueChanged<MediaServerItem> onPick;

  @override
  ConsumerState<_Library> createState() => _LibraryState();
}

class _LibraryState extends ConsumerState<_Library> {
  GuideChannel _channel = GuideChannel.tv;
  String _query = '';

  Future<List<XFile>> _pick() => openFiles(acceptedTypeGroups: [_channel == GuideChannel.tv ? _tvFiles : _radioFiles]);

  Future<void> _upload() async {
    final List<XFile> picked = await _pick();
    if (picked.isEmpty || !mounted) return;
    if (_channel == GuideChannel.radio) {
      startMediaUploads(context, ref, picked, contentType: 'radio_track');
      return;
    }
    startMediaUploads(
      context,
      ref,
      picked,
      contentType: 'other',
      doneMessage: (title) => '"$title" joined the loop; it plays after the sections',
    );
  }

  /// Uploads into a section: each video joins the end of the playlist there.
  Future<void> _uploadInto(TvSection section) async {
    final List<XFile> picked = await _pick();
    if (picked.isEmpty || !mounted) return;
    startMediaUploads(
      context,
      ref,
      picked,
      contentType: 'tv_filler',
      sectionId: section.id,
      doneMessage: (title) => '"$title" joined ${section.name}; it plays after the last video there',
    );
  }

  void _refresh() => ref
    ..invalidate(mediaServerItemsProvider)
    ..invalidate(tvSectionsProvider)
    ..invalidate(tvPlanProvider);

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    try {
      await action();
      _refresh();
      if (done != null && mounted) showAdminDesktopToast(context, done);
    } on Object catch (error) {
      if (mounted) showAdminDesktopToast(context, mediaErrorMessage(error), isError: true);
    }
  }

  Future<void> _addSection() async {
    final String? name = await _askName(context, title: 'New section', initial: '');
    if (name == null) return;
    await _run(
      () => ref.read(mediaServerRemoteDataSourceProvider).createTvSection(name),
      done: 'Added the $name section',
    );
  }

  Future<void> _sectionAction(String action, TvSection section, List<TvSection> sections) async {
    final datasource = ref.read(mediaServerRemoteDataSourceProvider);
    switch (action) {
      case 'rename':
        final String? name = await _askName(context, title: 'Rename section', initial: section.name);
        if (name == null || name == section.name) return;
        await _run(() => datasource.renameTvSection(section.id, name));
      case 'up' || 'down':
        final List<String> ids = [for (final TvSection s in sections) s.id];
        final int from = ids.indexOf(section.id);
        final int to = action == 'up' ? from - 1 : from + 1;
        if (to < 0 || to >= ids.length) return;
        ids
          ..removeAt(from)
          ..insert(to, section.id);
        await _run(() => datasource.setTvSectionOrder(ids));
      case 'delete':
        await _run(() => datasource.deleteTvSection(section.id), done: 'Deleted the ${section.name} section');
    }
  }

  Future<void> _reorder(List<MediaServerItem> videos, int from, int to) async {
    final List<String> ids = [for (final MediaServerItem v in videos) v.id];
    final String moved = ids.removeAt(from);
    ids.insert(to > from ? to - 1 : to, moved);
    await _run(() => ref.read(mediaServerRemoteDataSourceProvider).setMediaOrder(ids));
  }

  bool _matches(MediaServerItem i) => _query.isEmpty || i.title.toLowerCase().contains(_query.toLowerCase());

  String _length(MediaServerItem item) =>
      item.durationSeconds == null ? (item.isReady ? '–:––' : '…') : duration(item.durationSeconds!);

  /// A file dragged onto a channel at a set time: a radio file, or a members'
  /// sermon or message.
  Widget _draggable(MediaServerItem item, double pps) {
    final Widget tile = _LibraryTile(
      icon: _channel == GuideChannel.radio ? Icons.graphic_eq : Icons.movie_outlined,
      title: item.title,
      subtitle: !item.isReady
          ? 'Still processing'
          : (_channel == GuideChannel.tv ? 'Drag onto the timeline' : 'Radio track'),
      length: _length(item),
      trailing: MediaItemActions(item: item),
      onTap: () => widget.onPick(item),
    );
    return _dragToTimeline(item, tile, pps);
  }

  Widget _dragToTimeline(MediaServerItem item, Widget tile, double pps) {
    if (!item.isReady) return Opacity(opacity: 0.45, child: tile);
    return Draggable<_Drag>(
      data: _FileDrag(item, _channel),
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: _DragFeedback(title: item.title, lengthSeconds: item.durationSeconds ?? unknownLengthSeconds, pps: pps),
      child: MouseRegion(cursor: SystemMouseCursors.grab, child: tile),
    );
  }

  Future<void> _setFixed(MediaServerItem item, bool fixed) => _run(
    () => ref.read(mediaServerRemoteDataSourceProvider).updateMediaItem(item.id, tvFixed: fixed),
    done: fixed
        ? '"${item.title}" left the loop; drag it onto the timeline to set its time'
        : '"${item.title}" plays in the loop again',
  );

  /// A TV video. In the loop it places itself, so it isn't dragged onto the
  /// timeline; its handle reorders it within its group instead. Set to a fixed
  /// time, it leaves the loop and is dragged onto the timeline.
  Widget _playlistTile(MediaServerItem item, List<TvSection> sections, double pps, {int? index}) {
    final Widget tile = _LibraryTile(
      icon: item.tvFixed ? Icons.push_pin_outlined : Icons.playlist_play,
      title: item.title,
      subtitle: !item.isReady
          ? 'Still processing'
          : (item.tvFixed ? 'Fixed time · drag onto the timeline' : 'Plays in its turn'),
      length: _length(item),
      handle: index == null
          ? null
          : ReorderableDragStartListener(
              index: index,
              child: MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: Icon(Icons.drag_indicator, size: 14, color: _muted.withValues(alpha: 0.8)),
              ),
            ),
      trailing: MediaItemActions(
        item: item,
        onChanged: _refresh,
        extraActions: [
          if (item.tvFixed)
            MediaMenuAction(
              icon: Icons.playlist_play,
              label: 'Play in the loop',
              onSelected: () => unawaited(_setFixed(item, false)),
            )
          else
            MediaMenuAction(
              icon: Icons.push_pin_outlined,
              label: 'Fixed time (leave the loop)',
              onSelected: () => unawaited(_setFixed(item, true)),
            ),
          for (final TvSection s in sections)
            if (s.id != item.sectionId)
              MediaMenuAction(
                icon: Icons.drive_file_move_outline,
                label: 'Move to ${s.name}',
                onSelected: () => unawaited(
                  _run(
                    () => ref.read(mediaServerRemoteDataSourceProvider).updateMediaItem(item.id, sectionId: s.id),
                    done: '"${item.title}" now plays last in ${s.name}',
                  ),
                ),
              ),
        ],
      ),
      onTap: () => widget.onPick(item),
    );
    if (item.tvFixed) return _dragToTimeline(item, tile, pps);
    return item.isReady ? tile : Opacity(opacity: 0.45, child: tile);
  }

  List<Widget> _tvLibrary(List<MediaServerItem> all, double pps) {
    final List<TvSection> sections = ref.watch(tvSectionsProvider).value ?? const [];
    final Set<String> known = {for (final TvSection s in sections) s.id};
    final List<MediaServerItem> tv = all.where((i) => i.isTvVideo).toList();
    final List<MediaServerItem> unsorted = tv.where((i) => !known.contains(i.sectionId)).toList()
      ..sort(MediaServerItem.playOrder);
    final List<MediaServerItem> sermons = all
        .where((i) => (i.contentType == 'sermon' || i.contentType == 'message') && _matches(i))
        .toList();
    return [
      for (final (int n, TvSection section) in sections.indexed) ...[
        _SectionHeader(
          label: section.name,
          count: tv.where((i) => i.sectionId == section.id).length,
          uploadTooltip: 'Upload into ${section.name}',
          onUpload: () => _uploadInto(section),
          menuTooltip: 'Manage the ${section.name} section',
          menu: [
            const PopupMenuItem(value: 'rename', child: Text('Rename')),
            if (n > 0) const PopupMenuItem(value: 'up', child: Text('Play earlier')),
            if (n < sections.length - 1) const PopupMenuItem(value: 'down', child: Text('Play later')),
            const PopupMenuDivider(),
            const PopupMenuItem(value: 'delete', child: Text('Delete section')),
          ],
          onMenu: (action) => _sectionAction(action, section, sections),
        ),
        ..._sectionVideos(
          (tv.where((i) => i.sectionId == section.id).toList()..sort(MediaServerItem.playOrder)),
          sections,
          pps,
          empty: 'Nothing in ${section.name} yet. Use the upload arrow above.',
        ),
      ],
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: _addSection,
          style: TextButton.styleFrom(foregroundColor: _muted, visualDensity: VisualDensity.compact),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('New section', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ),
      _SectionHeader(
        label: 'Not sorted yet',
        count: unsorted.length,
        uploadTooltip: 'Upload videos without a section',
        onUpload: _upload,
      ),
      ..._sectionVideos(
        unsorted,
        sections,
        pps,
        empty: 'Videos without a section play after the sections. Move one into a section from its menu.',
      ),
      if (sermons.isNotEmpty) ...[
        _SectionHeader(label: "Members' sermons", count: sermons.length),
        for (final MediaServerItem item in sermons) _draggable(item, pps),
      ],
    ];
  }

  List<Widget> _sectionVideos(
    List<MediaServerItem> videos,
    List<TvSection> sections,
    double pps, {
    required String empty,
  }) {
    if (videos.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
          child: Text(empty, style: _tiny),
        ),
      ];
    }
    // While searching, only the matches show, so there's nothing to reorder.
    if (_query.isNotEmpty) {
      return [for (final MediaServerItem v in videos.where(_matches)) _playlistTile(v, sections, pps)];
    }
    return [
      ReorderableListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        onReorder: (from, to) => unawaited(_reorder(videos, from, to)),
        children: [
          for (final (int i, MediaServerItem v) in videos.indexed)
            KeyedSubtree(
              key: ValueKey(v.id),
              child: _playlistTile(v, sections, pps, index: i),
            ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    refreshLibraryOnUploads(ref);
    final double pps = widget.ppm / 60;
    final List<MediaServerItem> all = ref.watch(mediaServerItemsProvider).value ?? const [];
    final List<MediaServerItem> radio = all.where((i) => i.contentType == 'radio_track' && _matches(i)).toList();
    return _Panel(
      padding: const EdgeInsets.all(AppSpacing.sm),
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
              if (_channel == GuideChannel.radio)
                IconButton(
                  tooltip: 'Upload radio audio',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.upload_outlined, size: 18),
                  onPressed: _upload,
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 32,
            child: TextField(
              style: _small,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search, size: 16),
                prefixIconConstraints: BoxConstraints(minWidth: 32),
                hintText: 'Search the library',
                contentPadding: EdgeInsets.symmetric(vertical: 6),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          const SizedBox(height: 6),
          if (_channel == GuideChannel.radio)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Draggable<_Drag>(
                data: const _LiveSlotDrag(),
                dragAnchorStrategy: pointerDragAnchorStrategy,
                feedback: _DragFeedback(title: 'Live slot', lengthSeconds: 3600, pps: pps),
                child: const _LibraryTile(
                  icon: Icons.mic,
                  iconColor: _live,
                  title: 'Live slot',
                  subtitle: 'Presenter or service',
                  length: '1:00:00',
                ),
              ),
            ),
          Expanded(
            child: _channel == GuideChannel.tv
                ? ListView(children: _tvLibrary(all, pps))
                : radio.isEmpty
                ? Center(
                    child: Text(
                      _query.isEmpty ? 'No files yet. Upload with the button above.' : 'Nothing matches "$_query".',
                      textAlign: TextAlign.center,
                      style: _tiny,
                    ),
                  )
                : ListView(children: [for (final MediaServerItem item in radio) _draggable(item, pps)]),
          ),
        ],
      ),
    );
  }
}

/// A library group's heading: its name and count, with its own upload button
/// and menu when it has them.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.label,
    required this.count,
    this.uploadTooltip,
    this.onUpload,
    this.menuTooltip,
    this.menu = const [],
    this.onMenu,
  });

  final String label;
  final int? count;
  final String? uploadTooltip;
  final VoidCallback? onUpload;
  final String? menuTooltip;
  final List<PopupMenuEntry<String>> menu;
  final ValueChanged<String>? onMenu;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.only(left: 4),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          Text(
            label.toUpperCase(),
            style: _tiny.copyWith(color: _ink, fontWeight: FontWeight.w800, letterSpacing: 0.6),
          ),
          if (count != null) ...[
            const SizedBox(width: 6),
            Text('$count', style: _tiny),
          ],
          const Spacer(),
          if (onUpload != null)
            IconButton(
              tooltip: uploadTooltip,
              visualDensity: VisualDensity.compact,
              iconSize: 16,
              icon: const Icon(Icons.upload_outlined, color: _ink),
              onPressed: onUpload,
            ),
          if (menu.isNotEmpty)
            PopupMenuButton<String>(
              tooltip: menuTooltip,
              iconSize: 16,
              icon: const Icon(Icons.more_horiz, color: _muted),
              onSelected: onMenu,
              itemBuilder: (context) => menu,
            ),
        ],
      ),
    );
  }
}

/// Asks for a section's name; null when cancelled or left blank.
Future<String?> _askName(BuildContext context, {required String title, required String initial}) async {
  final TextEditingController controller = TextEditingController(text: initial);
  final String? name = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 320,
        child: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 80,
          decoration: const InputDecoration(hintText: 'e.g. Testimonies'),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.of(context).pop(controller.text), child: const Text('Save')),
      ],
    ),
  );
  controller.dispose();
  final String trimmed = name?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

class _LibraryTile extends StatelessWidget {
  const _LibraryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.length,
    this.iconColor,
    this.trailing,
    this.onTap,
    this.handle,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final String length;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Replaces the drag dots, e.g. with a reorder handle.
  final Widget? handle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(left: 4),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: _line)),
        ),
        child: Row(
          children: [
            handle ?? Icon(Icons.drag_indicator, size: 14, color: _muted.withValues(alpha: 0.5)),
            Icon(icon, size: 15, color: iconColor ?? _muted),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _small.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: _tiny),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              length,
              style: _small.copyWith(fontWeight: FontWeight.w700, fontFeatures: _tabular),
            ),
            if (trailing != null) SizedBox(width: 32, child: trailing),
          ],
        ),
      ),
    );
  }
}
