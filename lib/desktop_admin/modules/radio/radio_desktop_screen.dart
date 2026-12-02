import 'dart:async';

import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/env.dart';
import '../../../core/theming/app_colors.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../core/widgets/premium_toast.dart';
import '../../../features/live_church/domain/entities/radio.dart';
import '../../../features/live_church/domain/entities/tv_channel.dart';
import '../../../features/live_church/presentation/providers/media_server_provider.dart';
import '../../../features/live_production/data/radio_mic_level_monitor.dart';
import '../../../features/live_production/presentation/providers/radio_mic_controller.dart';
import '../../widgets/admin_form_dialog.dart';
import '../../widgets/control_room_theme.dart';
import '../../widgets/media_item_actions.dart';

const List<String> _weekdays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

const XTypeGroup _audioTypes = XTypeGroup(label: 'audio', extensions: ['mp3', 'm4a', 'wav', 'aac', 'ogg', 'flac']);

const Color _onAir = AppColors.tallyProgram;
const Color _ink = AppColors.studioInk;
const Color _muted = AppColors.studioMuted;
const Color _line = AppColors.studioLine;
const Color _raised = AppColors.studioRaised;
const Color _panel = AppColors.studioPanel;
const Color _accent = AppColors.railAccent;
const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

String _hhmm(int minutes) =>
    '${(minutes ~/ 60 % 24).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

String _duration(int? seconds) {
  if (seconds == null) return '';
  final int h = seconds ~/ 3600;
  final int m = (seconds % 3600) ~/ 60;
  return h > 0 ? '${h}h ${m.toString().padLeft(2, '0')}m' : '$m:${(seconds % 60).toString().padLeft(2, '0')}';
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
  RadioOnAirKind.live => 'Live · presenter',
  RadioOnAirKind.studio => 'Live · from the Studio',
  RadioOnAirKind.scheduled => 'Programme',
  RadioOnAirKind.rotation => 'Rotation',
  RadioOnAirKind.off => 'Off air',
};

/// Radio: a dark studio room for the station. The presenter's mic desk (level
/// meter, Go live, talk timer, show notes) on the left; the running order
/// (now, play next, later today) and the weekly programme in the middle; the
/// cartwall and the audio library on the right. When nobody is live, the
/// programme and the rotation play by themselves.
class RadioDesktopScreen extends ConsumerWidget {
  const RadioDesktopScreen({super.key, @visibleForTesting this.mediaServerConfigured});

  /// Tests set this; the app reads it from the build's settings.
  final bool? mediaServerConfigured;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!(mediaServerConfigured ?? Env.isMediaServerConfigured)) {
      return const Center(child: Text('The media server is not configured for this build (MEDIA_SERVER_BASE_URL).'));
    }
    return Theme(
      data: controlRoomTheme(Theme.of(context)),
      child: Builder(
        builder: (context) => ColoredBox(
          color: AppColors.studioGround,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _StationBar(),
                if (Env.mediaServerAdminToken.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      'This build has no upload token (env/admin.json), so going live, uploads and programme changes will be refused.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.studioWarn),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bool roomy = constraints.maxWidth >= 1240;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(width: roomy ? 316 : 272, child: const _MicDesk()),
                          const SizedBox(width: AppSpacing.md),
                          const Expanded(child: _RunningOrderPanel()),
                          const SizedBox(width: AppSpacing.md),
                          SizedBox(width: roomy ? 380 : 330, child: const _CartAndLibrary()),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Seconds-ticking rebuilds for clocks.
mixin _Ticking<T extends StatefulWidget> on State<T> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

/// The station's header: the ON AIR light, what's on now and next, and the
/// studio clock.
class _StationBar extends ConsumerStatefulWidget {
  const _StationBar();

  @override
  ConsumerState<_StationBar> createState() => _StationBarState();
}

class _StationBarState extends ConsumerState<_StationBar> with _Ticking {
  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final RadioNow? now = ref.watch(radioNowProvider).value;
    final RadioMicState mic = ref.watch(radioMicControllerProvider);
    final bool live = (now?.kind.isLive ?? false) || mic.status == RadioMicStatus.live;
    final bool off = now == null || now.kind == RadioOnAirKind.off;
    final DateTime wall = DateTime.now();
    final String wallClock =
        '${wall.hour.toString().padLeft(2, '0')}:${wall.minute.toString().padLeft(2, '0')}:${wall.second.toString().padLeft(2, '0')}';
    final DateTime? since = mic.since ?? (now?.kind.isLive ?? false ? now?.startedAt : null);

    return Container(
      height: 88,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: live ? _onAir.withValues(alpha: 0.6) : _line),
      ),
      child: Row(
        children: [
          _OnAirLamp(lit: live),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  now == null ? 'CHECKING THE STATION…' : _kindLabel(now.kind).toUpperCase(),
                  style: text.labelSmall?.copyWith(
                    color: live ? _onAir : _muted,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  now == null
                      ? ''
                      : off
                      ? 'The station isn’t running on the media server'
                      : (now.title.isEmpty ? 'Awaken Radio' : now.title),
                  style: text.titleLarge?.copyWith(color: _ink, fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (!off && (now.nextTitle ?? '').isNotEmpty) ...[
            Container(width: 1, height: 44, color: _line),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'UP NEXT',
                    style: text.labelSmall?.copyWith(color: _muted, letterSpacing: 1.4, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    now.nextTitle!,
                    style: text.titleSmall?.copyWith(color: _ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(width: AppSpacing.lg),
          if (since != null && live) ...[
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'ON AIR FOR',
                  style: text.labelSmall?.copyWith(color: _muted, letterSpacing: 1.4, fontWeight: FontWeight.w700),
                ),
                Text(
                  _clock(wall.difference(since)),
                  style: text.titleLarge?.copyWith(color: _onAir, fontFeatures: _tabular, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.xl),
          ],
          Text(
            wallClock,
            style: text.displaySmall?.copyWith(
              color: _ink,
              fontFeatures: _tabular,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _OnAirLamp extends StatelessWidget {
  const _OnAirLamp({required this.lit});

  final bool lit;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: lit ? 'On air' : 'Not live',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: lit ? _onAir : _raised,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: lit ? _onAir : _line),
          boxShadow: lit ? [BoxShadow(color: _onAir.withValues(alpha: 0.55), blurRadius: 22, spreadRadius: 1)] : null,
        ),
        child: Text(
          'ON AIR',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: lit ? Colors.white : _muted.withValues(alpha: 0.6),
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
          ),
        ),
      ),
    );
  }
}

/// A dark panel with a small caps title and optional tools.
class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.tools = const [], this.expand = true});

  final String title;
  final Widget child;
  final List<Widget> tools;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final Widget body = Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md), child: child);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.xs),
              child: Row(
                children: [
                  Text(
                    title.toUpperCase(),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: _muted,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  ...tools,
                ],
              ),
            ),
          ),
          if (expand) Expanded(child: body) else body,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mic desk

class _MicDesk extends ConsumerStatefulWidget {
  const _MicDesk();

  @override
  ConsumerState<_MicDesk> createState() => _MicDeskState();
}

class _MicDeskState extends ConsumerState<_MicDesk> with _Ticking {
  final RadioMicLevelMonitor _monitor = RadioMicLevelMonitor();
  String? _monitoring;
  bool _savingFollow = false;

  @override
  void dispose() {
    unawaited(_monitor.dispose());
    super.dispose();
  }

  void _monitorInput(String? id) {
    if (id == _monitoring) return;
    _monitoring = id;
    if (id == null) {
      unawaited(_monitor.stop());
    } else {
      unawaited(_monitor.start(id));
    }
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
    final bool micBusy = mic.status != RadioMicStatus.off;
    _monitorInput(mic.inputId);

    return _Panel(
      title: 'Mic desk',
      child: ListView(
        children: [
          Row(
            children: [
              Expanded(
                child: mic.inputs == null
                    ? Text('Looking for microphones…', style: text.bodyMedium?.copyWith(color: _muted))
                    : mic.inputs!.isEmpty
                    ? Text('No microphone or sound input found on this PC.', style: text.bodyMedium?.copyWith(color: _muted))
                    : DropdownButtonFormField<String>(
                        initialValue: mic.inputId,
                        isExpanded: true,
                        dropdownColor: _raised,
                        decoration: const InputDecoration(labelText: 'Microphone'),
                        items: [
                          for (final input in mic.inputs!)
                            DropdownMenuItem(value: input.id, child: Text(input.name, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: micBusy ? null : (id) => id == null ? null : mics.selectInput(id),
                      ),
              ),
              IconButton(
                tooltip: 'Look for microphones again',
                onPressed: micBusy ? null : mics.loadInputs,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          StreamBuilder<MicLevel>(
            stream: _monitor.levels,
            initialData: MicLevel.silent,
            builder: (context, snapshot) => _LevelMeter(level: snapshot.data ?? MicLevel.silent),
          ),
          const SizedBox(height: AppSpacing.lg),
          _GoLiveButton(mic: mic, onGoLive: mic.input == null ? null : mics.goLive, onEnd: mics.endBroadcast),
          if (mic.problem != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(mic.problem!, style: text.bodySmall?.copyWith(color: const Color(0xFFFFB4AB))),
          ],
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            decoration: BoxDecoration(color: _raised, borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Same as the Studio', style: text.bodyMedium?.copyWith(color: _ink)),
                      Text(
                        'While the Studio is live, carry the service’s sound',
                        style: text.bodySmall?.copyWith(color: _muted),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: now?.followStudio ?? false,
                  onChanged: now == null || _savingFollow ? null : _setFollow,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _TalkTimer(),
          const SizedBox(height: AppSpacing.lg),
          const _ShowNotes(),
        ],
      ),
    );
  }
}

/// A broadcast-style LED meter: green to -18 dB, amber to -6, red above, with
/// a peak marker.
class _LevelMeter extends StatelessWidget {
  const _LevelMeter({required this.level});

  final MicLevel level;
  static const int _segments = 28;
  static const double _floor = -60;

  double _fraction(double db) => ((db - _floor) / -_floor).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final int lit = (_fraction(level.rms) * _segments).round();
    final int peak = (_fraction(level.peak) * _segments).round() - 1;
    final bool hearing = level.peak > -50;
    return Semantics(
      label: 'Microphone level',
      value: hearing ? '${level.peak.round()} decibels' : 'silent',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'LEVEL',
                  style: text.labelSmall?.copyWith(color: _muted, letterSpacing: 1.4, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                hearing ? '${level.peak.toStringAsFixed(0)} dB' : 'No sound',
                style: text.labelSmall?.copyWith(color: level.peak > -6 ? _onAir : _muted, fontFeatures: _tabular),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 22,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < _segments; i++) ...[
                  if (i > 0) const SizedBox(width: 2),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: _segmentColor(i).withValues(alpha: i < lit || i == peak ? 1 : 0.18),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final String mark in const ['-60', '-40', '-18', '-6', '0'])
                Text(mark, style: text.labelSmall?.copyWith(color: _muted.withValues(alpha: 0.7), fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Color _segmentColor(int i) {
    final double db = _floor + (i + 1) / _segments * -_floor;
    if (db > -6) return _onAir;
    if (db > -18) return AppColors.studioWarn;
    return AppColors.tallyPreview;
  }
}

class _GoLiveButton extends StatelessWidget {
  const _GoLiveButton({required this.mic, required this.onGoLive, required this.onEnd});

  final RadioMicState mic;
  final VoidCallback? onGoLive;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final bool busy = mic.status != RadioMicStatus.off;
    final String label = switch (mic.status) {
      RadioMicStatus.starting => 'Starting…',
      RadioMicStatus.reconnecting => 'Reconnecting…',
      RadioMicStatus.live => 'End broadcast  ${_clock(DateTime.now().difference(mic.since ?? DateTime.now()))}',
      RadioMicStatus.off => 'Go live',
    };
    return SizedBox(
      height: 64,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: busy ? _onAir : _accent,
          foregroundColor: busy ? Colors.white : AppColors.studioGround,
          disabledBackgroundColor: _raised,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, fontFeatures: _tabular),
        ),
        icon: Icon(busy ? Icons.stop_circle_outlined : Icons.mic, size: 26),
        label: Text(label),
        onPressed: busy ? onEnd : onGoLive,
      ),
    );
  }
}

/// A segment timer for the presenter: counts up, turns amber at the target.
class _TalkTimer extends StatefulWidget {
  const _TalkTimer();

  @override
  State<_TalkTimer> createState() => _TalkTimerState();
}

class _TalkTimerState extends State<_TalkTimer> {
  final Stopwatch _watch = Stopwatch();
  Timer? _ticker;
  int _targetMinutes = 5;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      if (_watch.isRunning) {
        _watch.stop();
        _ticker?.cancel();
      } else {
        _watch.start();
        _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
          if (mounted) setState(() {});
        });
      }
    });
  }

  void _reset() {
    setState(() {
      _watch
        ..stop()
        ..reset();
      _ticker?.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final Duration elapsed = _watch.elapsed;
    final bool over = _targetMinutes > 0 && elapsed.inSeconds >= _targetMinutes * 60;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'TALK TIMER',
                overflow: TextOverflow.ellipsis,
                style: text.labelSmall?.copyWith(color: _muted, letterSpacing: 1.4, fontWeight: FontWeight.w700),
              ),
            ),
            DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _targetMinutes,
                isDense: true,
                dropdownColor: _raised,
                style: text.bodySmall?.copyWith(color: _muted),
                items: [
                  for (final int m in const [0, 2, 5, 10, 15, 30])
                    DropdownMenuItem(value: m, child: Text(m == 0 ? 'No target' : 'Target $m min')),
                ],
                onChanged: (m) => setState(() => _targetMinutes = m ?? 0),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: Text(
                _clock(elapsed),
                style: text.displaySmall?.copyWith(
                  color: over ? AppColors.studioWarn : _ink,
                      fontFeatures: _tabular,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton.filledTonal(
              tooltip: _watch.isRunning ? 'Pause' : 'Start',
              onPressed: _toggle,
              icon: Icon(_watch.isRunning ? Icons.pause : Icons.play_arrow),
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton(tooltip: 'Reset', onPressed: _reset, icon: const Icon(Icons.restart_alt)),
          ],
        ),
      ],
    );
  }
}

/// The presenter's notes for the show, kept on this PC between sessions.
class _ShowNotes extends StatefulWidget {
  const _ShowNotes();

  @override
  State<_ShowNotes> createState() => _ShowNotesState();
}

class _ShowNotesState extends State<_ShowNotes> {
  static const String _pref = 'radio.showNotes';
  final TextEditingController _notes = TextEditingController();
  Timer? _save;

  @override
  void initState() {
    super.initState();
    unawaited(
      SharedPreferences.getInstance().then((prefs) {
        if (mounted && _notes.text.isEmpty) _notes.text = prefs.getString(_pref) ?? '';
      }),
    );
  }

  @override
  void dispose() {
    _save?.cancel();
    unawaited(SharedPreferences.getInstance().then((prefs) => prefs.setString(_pref, _notes.text)));
    _notes.dispose();
    super.dispose();
  }

  void _changed(String _) {
    _save?.cancel();
    _save = Timer(const Duration(milliseconds: 600), () async {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_pref, _notes.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'SHOW NOTES',
          style: text.labelSmall?.copyWith(color: _muted, letterSpacing: 1.4, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: _notes,
          onChanged: _changed,
          minLines: 6,
          maxLines: 12,
          style: text.bodyMedium?.copyWith(color: _ink, height: 1.45),
          decoration: const InputDecoration(
            hintText: 'Announcements, scripture, guest names, phone-in number…',
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Running order and programme

class _RunningOrderPanel extends ConsumerStatefulWidget {
  const _RunningOrderPanel();

  @override
  ConsumerState<_RunningOrderPanel> createState() => _RunningOrderPanelState();
}

class _RunningOrderPanelState extends ConsumerState<_RunningOrderPanel> {
  bool _week = false;

  Future<void> _addEntry() {
    final List<MediaServerItem> recordings = (ref.read(mediaServerItemsProvider).value ?? const [])
        .where((item) => item.contentType == 'radio_track' && item.isReady)
        .toList();
    return showRadioProgrammeDialog(context, ref, recordings);
  }

  @override
  Widget build(BuildContext context) {
    return _Panel(
      title: _week ? 'Programme' : 'Running order',
      tools: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          segments: const [
            ButtonSegment(value: false, label: Text('Today')),
            ButtonSegment(value: true, label: Text('This week')),
          ],
          selected: {_week},
          onSelectionChanged: (s) => setState(() => _week = s.first),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton(
          tooltip: 'Add to the programme',
          icon: const Icon(Icons.add),
          onPressed: _addEntry,
        ),
      ],
      child: _week ? const _WeekProgramme() : const _RunningOrder(),
    );
  }
}

Future<void> showRadioProgrammeDialog(
  BuildContext context,
  WidgetRef ref,
  List<MediaServerItem> recordings, {
  String? itemId,
}) {
  return showAdminFormDialog(
    context: context,
    title: 'Add to the programme',
    child: _EntryForm(
      recordings: recordings,
      initialItemId: itemId,
      initialLive: recordings.isEmpty,
      onSaved: () {
        ref.invalidate(radioScheduleProvider);
        Navigator.of(context).pop();
      },
    ),
  );
}

/// Now, the play-next queue (drag to reorder), what the rotation plays after
/// that, and the rest of today's programme.
class _RunningOrder extends ConsumerStatefulWidget {
  const _RunningOrder();

  @override
  ConsumerState<_RunningOrder> createState() => _RunningOrderState();
}

class _RunningOrderState extends ConsumerState<_RunningOrder> with _Ticking {
  List<RadioQueueEntry>? _optimistic;

  Future<void> _reorder(List<RadioQueueEntry> queue, int from, int to) async {
    final List<RadioQueueEntry> next = [...queue];
    final RadioQueueEntry moved = next.removeAt(from);
    next.insert(to > from ? to - 1 : to, moved);
    setState(() => _optimistic = next);
    try {
      await ref.read(mediaServerRemoteDataSourceProvider).setRadioQueueOrder(next.map((e) => e.id).toList());
    } on Object catch (error) {
      if (mounted) showPremiumToast(context, _errorMessage(error));
    }
    ref.invalidate(radioQueueProvider);
  }

  Future<void> _remove(RadioQueueEntry entry) async {
    try {
      await ref.read(mediaServerRemoteDataSourceProvider).removeQueuedRadioTrack(entry.id);
    } on Object catch (error) {
      if (mounted) showPremiumToast(context, _errorMessage(error));
    }
    ref
      ..invalidate(radioQueueProvider)
      ..invalidate(radioNowProvider);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final RadioNow? now = ref.watch(radioNowProvider).value;
    ref.listen(radioQueueProvider, (_, _) => _optimistic = null);
    final List<RadioQueueEntry> queue = _optimistic ?? ref.watch(radioQueueProvider).value ?? const [];
    final List<RadioScheduleEntry> schedule = ref.watch(radioScheduleProvider).value ?? const [];
    final DateTime clock = DateTime.now();
    final int minuteNow = clock.hour * 60 + clock.minute;
    final List<RadioScheduleEntry> laterToday = schedule
        .where((e) => e.airsOn(DateUtils.dateOnly(clock)) && e.startMinutes > minuteNow)
        .toList()
      ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    final bool off = now == null || now.kind == RadioOnAirKind.off;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _NowPlayingCard(now: now, clock: clock),
        ),
        SliverToBoxAdapter(
          child: _SectionLabel(
            'Play next',
            trailing: queue.isEmpty ? null : '${queue.length} queued',
          ),
        ),
        if (queue.isEmpty)
          const SliverToBoxAdapter(
            child: _Hint('Nothing queued. Press “Play next” on a track in the library to play it straight after this one.'),
          )
        else
          SliverReorderableList(
            itemCount: queue.length,
            onReorder: (from, to) => _reorder(queue, from, to),
            itemBuilder: (context, index) {
              final RadioQueueEntry entry = queue[index];
              return _OrderRow(
                key: ValueKey(entry.id),
                lead: ReorderableDragStartListener(
                  index: index,
                  child: const MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Icon(Icons.drag_indicator, size: 20),
                  ),
                ),
                number: '${index + 1}',
                title: entry.title,
                detail: _duration(entry.durationSeconds),
                trailing: IconButton(
                  tooltip: 'Take out of the queue',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => _remove(entry),
                ),
              );
            },
          ),
        if (!off && (now.nextTitle ?? '').isNotEmpty && queue.isEmpty) ...[
          const SliverToBoxAdapter(child: _SectionLabel('Then')),
          SliverToBoxAdapter(
            child: _OrderRow(
              lead: const Icon(Icons.shuffle, size: 18),
              title: now.nextTitle!,
              detail: 'from the rotation',
            ),
          ),
        ],
        const SliverToBoxAdapter(child: _SectionLabel('Later today')),
        if (laterToday.isEmpty)
          const SliverToBoxAdapter(
            child: _Hint('No more programmes today. The rotation plays until the next one.'),
          )
        else
          SliverList.list(
            children: [
              for (final RadioScheduleEntry entry in laterToday)
                _OrderRow(
                  lead: Text(
                    _hhmm(entry.startMinutes),
                    style: text.bodyMedium?.copyWith(color: _ink, fontFeatures: _tabular, fontWeight: FontWeight.w700),
                  ),
                  title: entry.title,
                  detail: entry.isLive ? 'Live slot' : 'Recording · ${entry.mediaTitle ?? ''}',
                  live: entry.isLive,
                ),
            ],
          ),
      ],
    );
  }
}

class _NowPlayingCard extends StatelessWidget {
  const _NowPlayingCard({required this.now, required this.clock});

  final RadioNow? now;
  final DateTime clock;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final RadioNow? now = this.now;
    final bool live = now?.kind.isLive ?? false;
    final bool off = now == null || now.kind == RadioOnAirKind.off;
    final DateTime? startedAt = now?.startedAt;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: live
              ? [_onAir.withValues(alpha: 0.28), _raised]
              : [AppColors.railOlive.withValues(alpha: 0.55), _raised],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: live ? _onAir.withValues(alpha: 0.5) : _line),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.studioGround.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              live ? Icons.mic : (off ? Icons.portable_wifi_off : Icons.graphic_eq),
              color: live ? _onAir : _accent,
              size: 32,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  off ? 'OFF AIR' : 'NOW · ${_kindLabel(now.kind).toUpperCase()}',
                  style: text.labelSmall?.copyWith(
                    color: live ? _onAir : _accent,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  off ? 'Nothing is playing' : (now.title.isEmpty ? 'Awaken Radio' : now.title),
                  style: text.titleLarge?.copyWith(color: _ink, fontWeight: FontWeight.w700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (!off && startedAt != null)
            Text(
              _clock(clock.difference(startedAt)),
              style: text.titleMedium?.copyWith(color: _muted, fontFeatures: _tabular),
            ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label, {this.trailing});

  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: _muted,
      letterSpacing: 1.4,
      fontWeight: FontWeight.w700,
    );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
      child: Row(
        children: [
          Text(label.toUpperCase(), style: style),
          const Spacer(),
          if (trailing != null) Text(trailing!, style: style?.copyWith(letterSpacing: 0)),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Text(message, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: _muted)),
  );
}

/// One line of the running order.
class _OrderRow extends StatelessWidget {
  const _OrderRow({
    required this.lead,
    required this.title,
    this.detail = '',
    this.number,
    this.trailing,
    this.live = false,
    this.leadWidth = 52,
    super.key,
  });

  final Widget lead;
  final String title;
  final String detail;
  final String? number;
  final Widget? trailing;
  final bool live;
  final double leadWidth;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        color: _raised,
        borderRadius: BorderRadius.circular(8),
        border: live ? const Border(left: BorderSide(color: _onAir, width: 3)) : null,
      ),
      child: Row(
        children: [
          SizedBox(width: leadWidth, child: Align(alignment: Alignment.centerLeft, child: lead)),
          if (number != null)
            SizedBox(
              width: 24,
              child: Text(number!, style: text.bodySmall?.copyWith(color: _muted, fontFeatures: _tabular)),
            ),
          Expanded(
            child: Text(title, style: text.bodyMedium?.copyWith(color: _ink), overflow: TextOverflow.ellipsis),
          ),
          if (detail.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              flex: 0,
              child: Text(
                detail,
                style: text.bodySmall?.copyWith(color: _muted, fontFeatures: _tabular),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          ?trailing,
        ],
      ),
    );
  }
}

/// The next seven days, starting today: each day's slots in time order.
class _WeekProgramme extends ConsumerWidget {
  const _WeekProgramme();

  Future<void> _remove(BuildContext context, WidgetRef ref, RadioScheduleEntry entry) async {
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
      if (context.mounted) showPremiumToast(context, _errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    return ref.watch(radioScheduleProvider).when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text("Couldn't load the programme. ${_errorMessage(error)}")),
      data: (entries) {
        if (entries.isEmpty) {
          return const Center(
            child: _Hint(
              'Nothing scheduled yet. Uploaded audio plays in rotation around the clock; '
              'add programmes for set times, or live slots for presenters and services.',
            ),
          );
        }
        final DateTime today = DateUtils.dateOnly(DateTime.now());
        final List<Widget> rows = [];
        for (int i = 0; i < 7; i++) {
          final DateTime day = today.add(Duration(days: i));
          final List<RadioScheduleEntry> airing = entries.where((e) => e.airsOn(day)).toList()
            ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
          final String name = _weekdays[day.weekday % 7];
          rows.add(_SectionLabel(i == 0 ? 'Today · $name' : (i == 1 ? 'Tomorrow · $name' : name)));
          if (airing.isEmpty) rows.add(const _Hint('Rotation all day'));
          for (final RadioScheduleEntry entry in airing) {
            final Duration? length = entry.length;
            rows.add(
              _OrderRow(
                lead: Text(
                  _hhmm(entry.startMinutes),
                  style: text.bodyMedium?.copyWith(color: _ink, fontFeatures: _tabular, fontWeight: FontWeight.w700),
                ),
                title: entry.title,
                live: entry.isLive,
                detail: [
                  if (entry.isLive) 'Live' else entry.mediaTitle ?? 'Recording',
                  if (length != null) 'until ${_hhmm(entry.startMinutes + length.inMinutes)}',
                  if (entry.airDate != null) 'once' else 'weekly',
                ].join(' · '),
                trailing: IconButton(
                  tooltip: 'Remove from the programme',
                  icon: const Icon(Icons.delete_outline, size: 18),
                  onPressed: () => _remove(context, ref, entry),
                ),
              ),
            );
          }
        }
        return ListView(children: rows);
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Cartwall and library

class _CartAndLibrary extends StatelessWidget {
  const _CartAndLibrary();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Cartwall(),
        SizedBox(height: AppSpacing.md),
        Expanded(child: _Library()),
      ],
    );
  }
}

/// Jingle pads. They play over a live broadcast only (the server mixes them
/// under the presenter's microphone or the Studio's sound).
class _Cartwall extends ConsumerStatefulWidget {
  const _Cartwall();

  @override
  ConsumerState<_Cartwall> createState() => _CartwallState();
}

class _CartwallState extends ConsumerState<_Cartwall> {
  Timer? _poll;
  bool _live = false;
  String? _playing;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
    _poll = Timer.periodic(const Duration(seconds: 2), (_) => unawaited(_refresh()));
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final cart = await ref.read(mediaServerRemoteDataSourceProvider).getRadioCart();
      if (mounted && (cart.live != _live || cart.playing != _playing)) {
        setState(() {
          _live = cart.live;
          _playing = cart.playing;
        });
      }
    } on Object {
      if (mounted && _live) setState(() => _live = false);
    }
  }

  Future<void> _fire(MediaServerItem jingle) async {
    final source = ref.read(mediaServerRemoteDataSourceProvider);
    try {
      if (_playing == jingle.title) {
        await source.stopJingle();
        setState(() => _playing = null);
      } else {
        await source.fireJingle(jingle.id);
        setState(() => _playing = jingle.title);
      }
    } on Object catch (error) {
      if (mounted) showPremiumToast(context, _errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final List<MediaServerItem> jingles = (ref.watch(mediaServerItemsProvider).value ?? const [])
        .where((item) => item.contentType == 'jingle' && item.isReady)
        .toList();
    return _Panel(
      title: 'Cartwall',
      expand: false,
      tools: [
        if (_playing != null)
          TextButton.icon(
            onPressed: () async {
              await ref.read(mediaServerRemoteDataSourceProvider).stopJingle().catchError((_) {});
              if (mounted) setState(() => _playing = null);
            },
            icon: const Icon(Icons.stop, size: 18),
            label: const Text('Stop'),
          ),
      ],
      child: jingles.isEmpty
          ? const _Hint('Upload station IDs and jingles under Library → Jingles. Their pads appear here.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 1.7,
                  children: [
                    for (int i = 0; i < jingles.length && i < 9; i++)
                      _CartPad(
                        jingle: jingles[i],
                        slot: i + 1,
                        enabled: _live,
                        playing: _playing == jingles[i].title,
                        onTap: () => _fire(jingles[i]),
                      ),
                  ],
                ),
                if (!_live) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Pads work while you’re live (microphone or Studio).',
                    style: text.bodySmall?.copyWith(color: _muted),
                  ),
                ],
              ],
            ),
    );
  }
}

class _CartPad extends StatelessWidget {
  const _CartPad({
    required this.jingle,
    required this.slot,
    required this.enabled,
    required this.playing,
    required this.onTap,
  });

  final MediaServerItem jingle;
  final int slot;
  final bool enabled;
  final bool playing;
  final VoidCallback onTap;

  static const List<Color> _tints = [
    Color(0xFF3D6B57),
    Color(0xFF6B5A2E),
    Color(0xFF3B5A75),
    Color(0xFF6B3D4F),
    Color(0xFF55623A),
    Color(0xFF4A4775),
  ];

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final Color tint = _tints[(slot - 1) % _tints.length];
    return Tooltip(
      message: playing ? 'Stop "${jingle.title}"' : 'Play "${jingle.title}" over the live sound',
      child: Material(
        color: playing ? _onAir : (enabled ? tint : _raised),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: enabled || playing ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('$slot', style: text.labelSmall?.copyWith(color: _ink.withValues(alpha: 0.7))),
                    const Spacer(),
                    if (playing) const Icon(Icons.stop, size: 14, color: Colors.white),
                    if (!playing && jingle.durationSeconds != null)
                      Text(
                        _duration(jingle.durationSeconds),
                        style: text.labelSmall?.copyWith(color: _ink.withValues(alpha: 0.7), fontFeatures: _tabular),
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  jingle.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium?.copyWith(
                    color: enabled || playing ? Colors.white : _muted,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The station's audio: rotation tracks and cartwall jingles. Each file can be
/// queued to play next, put in the programme, edited, replaced or deleted.
class _Library extends ConsumerStatefulWidget {
  const _Library();

  @override
  ConsumerState<_Library> createState() => _LibraryState();
}

class _LibraryState extends ConsumerState<_Library> {
  bool _jingles = false;
  String? _uploadingTitle;
  double _progress = 0;

  String get _type => _jingles ? 'jingle' : 'radio_track';

  Future<void> _upload() async {
    final XFile? picked = await openFile(acceptedTypeGroups: [_audioTypes]);
    if (picked == null) return;
    final String title = picked.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
    final String type = _type;
    setState(() {
      _uploadingTitle = title;
      _progress = 0;
    });
    try {
      await ref.read(mediaServerRemoteDataSourceProvider).uploadMedia(
        file: picked,
        title: title,
        contentType: type,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      ref.invalidate(mediaServerItemsProvider);
      if (mounted) {
        showPremiumToast(
          context,
          type == 'jingle' ? 'Uploaded "$title". It’s on the cartwall.' : 'Uploaded "$title". It joins the rotation.',
        );
      }
    } on Object catch (error) {
      if (mounted) showPremiumToast(context, '${_errorMessage(error)} Upload the same file again to resume.');
    } finally {
      if (mounted) setState(() => _uploadingTitle = null);
    }
  }

  Future<void> _playNext(MediaServerItem item) async {
    try {
      await ref.read(mediaServerRemoteDataSourceProvider).queueRadioTrack(item.id);
      ref
        ..invalidate(radioQueueProvider)
        ..invalidate(radioNowProvider);
      if (mounted) showPremiumToast(context, '"${item.title}" plays next.');
    } on Object catch (error) {
      if (mounted) showPremiumToast(context, _errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final asyncLibrary = ref.watch(mediaServerItemsProvider);
    final List<MediaServerItem> all = asyncLibrary.value ?? const [];
    final List<MediaServerItem> items = all.where((item) => item.contentType == _type).toList();
    final List<MediaServerItem> recordings = all.where((i) => i.contentType == 'radio_track' && i.isReady).toList();
    final bool busy = _uploadingTitle != null;

    return _Panel(
      title: 'Library',
      tools: [
        IconButton(
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh),
          onPressed: () => ref
            ..invalidate(mediaServerItemsProvider)
            ..invalidate(radioScheduleProvider)
            ..invalidate(radioQueueProvider),
        ),
        IconButton(
          tooltip: _jingles ? 'Upload a jingle' : 'Upload audio',
          icon: const Icon(Icons.upload_outlined),
          onPressed: busy ? null : _upload,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                label: Text('Tracks (${all.where((i) => i.contentType == 'radio_track').length})'),
              ),
              ButtonSegment(value: true, label: Text('Jingles (${all.where((i) => i.contentType == 'jingle').length})')),
            ],
            selected: {_jingles},
            onSelectionChanged: (s) => setState(() => _jingles = s.first),
          ),
          if (busy) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('Uploading "$_uploadingTitle"… ${(_progress * 100).round()}%', style: text.bodySmall),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: _progress),
          ],
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: asyncLibrary.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text("Couldn't load the library. ${_errorMessage(error)}")),
              data: (_) => items.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Hint(
                            _jingles
                                ? 'Station IDs, jingles and sound effects (MP3, WAV). Keep them short.'
                                : 'Worship, sermons and shows (MP3, M4A, WAV). They play in rotation whenever nothing else is on.',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          FilledButton.icon(
                            onPressed: busy ? null : _upload,
                            icon: const Icon(Icons.upload_outlined),
                            label: Text(_jingles ? 'Upload a jingle' : 'Upload audio'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final MediaServerItem item = items[index];
                        return _OrderRow(
                          key: ValueKey(item.id),
                          leadWidth: 30,
                          lead: Icon(
                            _jingles ? Icons.campaign_outlined : Icons.graphic_eq,
                            size: 18,
                            color: item.isReady ? _accent : _muted,
                          ),
                          title: item.title,
                          detail: item.isReady ? _duration(item.durationSeconds) : 'Processing…',
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!_jingles) ...[
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Play next',
                                  icon: const Icon(Icons.queue_play_next, size: 18),
                                  onPressed: item.isReady ? () => _playNext(item) : null,
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Schedule at a set time',
                                  icon: const Icon(Icons.event_outlined, size: 18),
                                  onPressed: item.isReady
                                      ? () => showRadioProgrammeDialog(context, ref, recordings, itemId: item.id)
                                      : null,
                                ),
                              ],
                              MediaItemActions(item: item, color: _muted),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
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
