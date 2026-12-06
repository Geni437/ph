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
// guide reads, with the day's running order beneath. Files are dragged from
// the library onto a channel; every block is exactly as long as its file, and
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
    if (_zoom == null && asyncTv.hasValue) _zoom = _fittingZoom(all);
    final GuideBlock? selected = all.where((b) => b.id == _selectedId).firstOrNull;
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
                      onRemove: selected == null ? null : () => _remove(selected),
                      onMoveToDay: selected == null || !selected.weekly ? null : (d) => _moveToDay(selected, d),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Expanded(
                      child: _RunningOrder(
                        blocks: all,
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
                                        : blocks[GuideChannel.tv]!.where((b) => b.isOnAirAt(nowSecond)).firstOrNull,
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
    final String gapLabel = widget.channel == GuideChannel.tv ? 'filler' : 'the rotation';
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
          onTap: () => widget.onSelect(null),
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
                if (widget.blocks.isEmpty && !wanted)
                  Positioned(
                    left: 12,
                    top: 0,
                    bottom: 0,
                    child: Center(child: Text('Nothing scheduled: $gapLabel plays all day', style: _tiny)),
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
                      'Drag a file from the library onto a channel. It lands straight after whatever is already there, '
                      'at its exact length. Drag a programme to move it; click it to see it here.',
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
class _RunningOrder extends StatelessWidget {
  const _RunningOrder({
    required this.blocks,
    required this.nowSecond,
    required this.selectedId,
    required this.onSelect,
  });

  final List<GuideBlock> blocks;
  final int? nowSecond;
  final String? selectedId;
  final ValueChanged<GuideBlock> onSelect;

  @override
  Widget build(BuildContext context) {
    final List<GuideBlock> rows = blocks.where((b) => b.endSecond > 0).toList()
      ..sort(
        (a, b) =>
            a.startSecond != b.startSecond ? a.startSecond.compareTo(b.startSecond) : a.channel.index - b.channel.index,
      );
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
                  width: 90,
                  child: Text('REPEATS', style: head, textAlign: TextAlign.right),
                ),
              ],
            ),
          ),
          Expanded(
            child: rows.isEmpty
                ? const Center(child: Text('Nothing scheduled on this day yet.', style: _tiny))
                : ListView.builder(
                    itemCount: rows.length,
                    itemExtent: 30,
                    itemBuilder: (context, i) {
                      final GuideBlock b = rows[i];
                      final bool onAir = nowSecond != null && b.isOnAirAt(nowSecond!);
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
                                    color: ink,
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
                                width: 90,
                                child: Text(
                                  b.weekly ? 'Every ${_weekdayNames[b.dayOfWeek ?? 0].substring(0, 3)}' : 'Once',
                                  textAlign: TextAlign.right,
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
    final double pps = widget.ppm / 60;
    final List<MediaServerItem> items = (ref.watch(mediaServerItemsProvider).value ?? const [])
        .where(_belongs)
        .where((i) => _query.isEmpty || i.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();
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
              IconButton(
                tooltip: _channel == GuideChannel.tv ? 'Upload TV programmes' : 'Upload radio audio',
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
            child: items.isEmpty
                ? Center(
                    child: Text(
                      _query.isEmpty ? 'No files yet. Upload with the button above.' : 'Nothing matches "$_query".',
                      textAlign: TextAlign.center,
                      style: _tiny,
                    ),
                  )
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final MediaServerItem item = items[index];
                      final int? seconds = item.durationSeconds;
                      final Widget tile = _LibraryTile(
                        icon: _channel == GuideChannel.radio
                            ? Icons.graphic_eq
                            : (item.isFiller ? Icons.loop : Icons.movie_outlined),
                        title: item.title,
                        subtitle: !item.isReady
                            ? 'Still processing'
                            : (_channel == GuideChannel.tv ? (item.isFiller ? 'Filler' : 'Programme') : 'Radio track'),
                        length: seconds == null ? (item.isReady ? '–:––' : '…') : duration(seconds),
                        trailing: MediaItemActions(item: item),
                        onTap: () => widget.onPick(item),
                      );
                      if (!item.isReady) return Opacity(opacity: 0.45, child: tile);
                      return Draggable<_Drag>(
                        data: _FileDrag(item, _channel),
                        dragAnchorStrategy: pointerDragAnchorStrategy,
                        feedback: _DragFeedback(
                          title: item.title,
                          lengthSeconds: seconds ?? unknownLengthSeconds,
                          pps: pps,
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
    this.onTap,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final String length;
  final Widget? trailing;
  final VoidCallback? onTap;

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
            Icon(Icons.drag_indicator, size: 14, color: _muted.withValues(alpha: 0.5)),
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
