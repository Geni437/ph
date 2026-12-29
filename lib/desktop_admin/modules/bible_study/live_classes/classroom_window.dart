import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../features/live_production/data/radio_mic_broadcaster.dart';
import '../../../widgets/admin_form_dialog.dart';
import '../../../widgets/admin_status_chip.dart';
import 'class_broadcaster.dart';
import 'classroom_services.dart';
import 'live_class.dart';
import 'live_classes_panel.dart' show classTimeLabel;
import 'teacher_link.dart';

/// Opens the classroom for one class, full page in the admin.
Future<void> openClassroomWindow(BuildContext context, AdminLiveClass liveClass, String dayLabel) {
  return Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => ClassroomWindow(liveClass: liveClass, dayLabel: dayLabel),
  ));
}

enum _Phase { ready, starting, live, ended }

/// Where the teacher runs a live class, laid out like a video meeting: the
/// camera large in the middle (drawn by the app from GStreamer's pictures, no
/// window of its own), a control bar under it (mic, camera and mic choice,
/// Go live / End class, People), and the people panel on the right with
/// raised hands at the top. Video goes to our own relay (`class-…`); hands
/// and the speaking member's voice come through the class room on our
/// media server.
class ClassroomWindow extends ConsumerStatefulWidget {
  const ClassroomWindow({required this.liveClass, required this.dayLabel, super.key});

  final AdminLiveClass liveClass;
  final String dayLabel;

  @override
  ConsumerState<ClassroomWindow> createState() => _ClassroomWindowState();
}

class _ClassroomWindowState extends ConsumerState<ClassroomWindow> {
  late final ClassroomServices _services = ref.read(classroomServicesProvider);
  late final ClassMedia _media = _services.createMedia(onEnded: _mediaEnded);
  TeacherLink? _link;
  StreamSubscription<Uint8List>? _frameSub;
  Uint8List? _frame;
  Timer? _clock;
  DateTime? _liveSince;

  List<ClassCamera>? _cameras;
  List<RadioInput>? _mics;
  ClassCamera? _camera;
  RadioInput? _mic;

  _Phase _phase = _Phase.ready;
  TeacherClassState? _room;
  bool? _roomConnected;
  String? _error;
  bool _showPeople = true;

  /// The broadcast stopped by itself while the class was on, or the class
  /// was already on air when the classroom opened.
  late bool _dropped = widget.liveClass.status == AdminClassStatus.live;

  @override
  void initState() {
    super.initState();
    _frameSub = _media.frames.listen((f) {
      if (mounted) setState(() => _frame = f);
    });
    _link = _services.createLink(
      widget.liveClass.id,
      onState: (s) {
        if (mounted) setState(() => _room = s);
      },
      onAudio: _media.pushSpeaker,
      onEnded: () {
        unawaited(_media.stop());
        if (mounted) setState(() => _phase = _Phase.ended);
      },
      onConnection: (c) {
        if (!mounted) return;
        setState(() => _roomConnected = c);
        // Back after a drop while on air: make sure the room knows.
        if (c && _phase == _Phase.live) _link?.start();
      },
    )..open();
    unawaited(_loadDevices());
  }

  @override
  void dispose() {
    _clock?.cancel();
    unawaited(_frameSub?.cancel());
    unawaited(_link?.close());
    unawaited(_media.stop());
    super.dispose();
  }

  Future<void> _loadDevices() async {
    setState(() {
      _cameras = null;
      _mics = null;
    });
    final List<ClassCamera> cams;
    final List<RadioInput> mics;
    try {
      (cams, mics) = await (_services.cameras(), _services.microphones()).wait;
    } on Object {
      if (mounted) {
        setState(() {
          _cameras = const [];
          _mics = const [];
          _error = "Couldn't list this PC's cameras and microphones.";
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _cameras = cams;
      _mics = mics;
      _camera = cams.where((c) => c.path == _camera?.path).firstOrNull ?? cams.firstOrNull;
      _mic = mics.where((m) => m.id == _mic?.id).firstOrNull ?? mics.firstOrNull;
    });
    _preview();
  }

  /// Shows the chosen camera in the page while not on air.
  void _preview() {
    final ClassCamera? cam = _camera;
    if (cam == null || _onAir || _phase == _Phase.ended) return;
    setState(() => _frame = null);
    unawaited(_media.startPreview(cam).catchError((Object e) {
      if (mounted) setState(() => _error = "Couldn't start the camera. ($e)");
    }));
  }

  Future<void> _goLive() async {
    final ClassCamera? camera = _camera;
    final RadioInput? mic = _mic;
    if (camera == null || mic == null) return;
    setState(() {
      _phase = _Phase.starting;
      _error = null;
    });
    // Left or ended while starting: whatever started must not keep running.
    bool abandoned() => !mounted || _phase != _Phase.starting;
    try {
      final target = await _services.publishTarget(widget.liveClass.streamKey);
      if (abandoned()) return;
      await _media.start(camera: camera, mic: mic, rtmpUrl: target.rtmpUrl, wsUrl: target.wsUrl);
      if (abandoned()) {
        await _media.stop();
        return;
      }
    } on Object catch (e) {
      await _media.stop();
      if (mounted) {
        setState(() {
          _phase = _Phase.ready;
          _error = "Couldn't go live. Check the camera isn't open in another app, and the connection. ($e)";
        });
        _preview();
      }
      return;
    }
    _link?.start();
    unawaited(_services.markStatus(widget.liveClass.id, AdminClassStatus.live).catchError((Object _) {}));
    if (!mounted) return;
    _liveSince ??= DateTime.now();
    _clock?.cancel();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    setState(() {
      _phase = _Phase.live;
      _dropped = false;
    });
  }

  void _mediaEnded(String reason) {
    if (!mounted || _phase == _Phase.ended) return;
    final bool wasLive = _phase == _Phase.live;
    _clock?.cancel();
    setState(() {
      _phase = _Phase.ready;
      if (wasLive) _dropped = true;
      _error = wasLive
          ? 'The broadcast stopped: $reason. Members are waiting; go live again to carry on.'
          : '$reason. Check the camera, then refresh.';
    });
  }

  Future<bool> _confirmEnd() => showAdminConfirmDialog(
        context,
        title: 'End the class for everyone?',
        message: "Members see that the class has ended. You can't restart it after this.",
        confirmLabel: 'End class',
        cancelLabel: 'Keep teaching',
        isDestructive: true,
      );

  Future<void> _end() async {
    if (!await _confirmEnd()) return;
    await _endNow();
    if (mounted) setState(() => _phase = _Phase.ended);
  }

  Future<void> _endNow() async {
    _phase = _Phase.ended;
    _clock?.cancel();
    _link?.end();
    unawaited(_services.markStatus(widget.liveClass.id, AdminClassStatus.ended).catchError((Object _) {}));
    await _media.stop();
  }

  void _toggleMic() => setState(() => _media.micMuted = !_media.micMuted);
  void _toggleSpeaker() => setState(() => _media.speakerMuted = !_media.speakerMuted);

  Future<void> _openDevices() async {
    final ClassCamera? before = _camera;
    await showAdminFormDialog(
      context: context,
      title: 'Camera and microphone',
      child: StatefulBuilder(
        builder: (context, setLocal) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _camera?.path,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Camera'),
              items: [
                for (final ClassCamera cam in _cameras ?? const <ClassCamera>[])
                  DropdownMenuItem(value: cam.path, child: Text(cam.name, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (p) => setLocal(() => _camera = _cameras!.firstWhere((x) => x.path == p)),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _mic?.id,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Microphone'),
              items: [
                for (final RadioInput m in _mics ?? const <RadioInput>[])
                  DropdownMenuItem(value: m.id, child: Text(m.name, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (id) => setLocal(() => _mic = _mics!.firstWhere((x) => x.id == id)),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Look again'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    unawaited(_loadDevices());
                  },
                ),
                const Spacer(),
                FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
              ],
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (_camera?.path != before?.path) _preview();
  }

  bool get _onAir => _phase == _Phase.live || _phase == _Phase.starting;

  String get _statusLine {
    if (_phase == _Phase.starting) return 'Starting the camera…';
    if (_phase == _Phase.live) return 'Live · ${_room?.attendees ?? 0} watching';
    return (_dropped || (_room?.live ?? false)) ? 'Paused · members are waiting' : 'Not live yet';
  }

  String? get _elapsed {
    final DateTime? since = _liveSince;
    if (since == null || _phase != _Phase.live) return null;
    final Duration d = DateTime.now().difference(since);
    String two(int n) => n.toString().padLeft(2, '0');
    return d.inHours > 0 ? '${d.inHours}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}' : '${two(d.inMinutes)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AdminLiveClass c = widget.liveClass;
    return PopScope(
      canPop: _phase == _Phase.ended || (!_onAir && !_dropped && !(_room?.live ?? false)),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (!await _confirmEnd()) return;
        await _endNow();
        if (context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.title),
              Text(
                '${widget.dayLabel} · ${classTimeLabel(c.startsAt)} · ${c.minutes} min',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          actions: [
            StatusChip(
              _phase == _Phase.live ? 'LIVE' : 'Off air',
              tone: _phase == _Phase.live ? ChipTone.live : ChipTone.neutral,
              icon: _phase == _Phase.live ? Icons.sensors : null,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(_statusLine, style: text.titleSmall),
            if (_elapsed != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(_elapsed!, style: text.titleSmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            ],
            const SizedBox(width: AppSpacing.lg),
          ],
        ),
        body: _phase == _Phase.ended ? _ended(text, scheme) : _classroom(text, scheme),
      ),
    );
  }

  Widget _ended(TextTheme text, ColorScheme scheme) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('This class has ended', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.xs),
            Text('Members can still do the rest of the day in Prayer Watch.',
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.md),
            FilledButton(onPressed: () => Navigator.of(context).maybePop(), child: const Text('Back to classes')),
          ],
        ),
      );

  Widget _classroom(TextTheme text, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_roomConnected == false)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text('Reconnecting to the class room…', style: text.bodySmall?.copyWith(color: scheme.error)),
                  ),
                Expanded(child: _stage(text, scheme)),
                const SizedBox(height: AppSpacing.md),
                _controlBar(text, scheme),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: scheme.error)),
                ],
              ],
            ),
          ),
          if (_showPeople) ...[
            const SizedBox(width: AppSpacing.lg),
            SizedBox(width: 340, child: _peoplePanel(text, scheme)),
          ],
        ],
      ),
    );
  }

  Widget _stage(TextTheme text, ColorScheme scheme) {
    final bool loading = _cameras == null;
    final bool noCamera = !loading && _cameras!.isEmpty;
    final Uint8List? frame = _frame;
    final String? speaker = _room?.speakerId == null ? null : (_room?.speakerName ?? 'A member');
    const Color stageText = Colors.white;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: const Color(0xFF101414),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (frame != null)
              Image.memory(
                frame,
                key: const ValueKey('class-preview'),
                fit: BoxFit.contain,
                gaplessPlayback: true,
                excludeFromSemantics: true,
              )
            else
              Center(
                child: Text(
                  noCamera
                      ? 'No camera found. Plug one in, then refresh.'
                      : loading
                          ? 'Looking for cameras…'
                          : 'Starting your camera…',
                  style: text.bodyLarge?.copyWith(color: stageText.withValues(alpha: 0.8)),
                ),
              ),
            Positioned(
              left: AppSpacing.md,
              bottom: AppSpacing.md,
              child: _pill(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_media.micMuted) ...[
                      const Icon(Icons.mic_off, size: 16, color: stageText),
                      const SizedBox(width: 6),
                      const Text('Your mic is off', style: TextStyle(color: stageText)),
                    ] else
                      const Text('You', style: TextStyle(color: stageText)),
                  ],
                ),
              ),
            ),
            if (speaker != null)
              Positioned(
                top: AppSpacing.md,
                left: 0,
                right: 0,
                child: Center(
                  child: _pill(Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_media.speakerMuted ? Icons.mic_off : Icons.mic, size: 16, color: stageText),
                      const SizedBox(width: 6),
                      Text(_media.speakerMuted ? 'On air with $speaker (muted)' : 'On air with $speaker',
                          style: const TextStyle(color: stageText)),
                    ],
                  )),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _pill(Widget child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(999)),
        child: child,
      );

  Widget _controlBar(TextTheme text, ColorScheme scheme) {
    final bool ready = _camera != null && _mic != null;
    final bool muted = _media.micMuted;
    final int hands = _room?.hands.length ?? 0;
    return Row(
      children: [
        const Spacer(),
        IconButton.filledTonal(
          tooltip: muted ? 'Unmute your mic' : 'Mute your mic',
          iconSize: 22,
          style: muted ? IconButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError) : null,
          icon: Icon(muted ? Icons.mic_off : Icons.mic),
          onPressed: _toggleMic,
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton.filledTonal(
          tooltip: 'Camera and microphone',
          iconSize: 22,
          icon: const Icon(Icons.videocam_outlined),
          onPressed: _onAir || _cameras == null ? null : _openDevices,
        ),
        const SizedBox(width: AppSpacing.md),
        if (_phase == _Phase.live)
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
              minimumSize: const Size(0, 44),
            ),
            icon: const Icon(Icons.call_end, size: 18),
            label: const Text('End class'),
            onPressed: _end,
          )
        else ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            icon: _phase == _Phase.starting
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.sensors, size: 18),
            label: Text(_dropped ? 'Go live again' : 'Go live'),
            onPressed: _phase == _Phase.ready && ready ? _goLive : null,
          ),
          if (_dropped || (_room?.live ?? false)) ...[
            const SizedBox(width: AppSpacing.sm),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: _end,
              child: const Text('End class'),
            ),
          ],
        ],
        const Spacer(),
        Badge(
          isLabelVisible: hands > 0,
          label: Text('$hands'),
          child: IconButton.filledTonal(
            tooltip: _showPeople ? 'Hide people' : 'Show people',
            iconSize: 22,
            isSelected: _showPeople,
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            onPressed: () => setState(() => _showPeople = !_showPeople),
          ),
        ),
      ],
    );
  }

  Widget _peoplePanel(TextTheme text, ColorScheme scheme) {
    final TeacherClassState? r = _room;
    final List<RaisedHand> hands = r?.hands ?? const [];
    final List<String> names = r?.names ?? const [];
    final Set<String> raised = {for (final RaisedHand h in hands) h.name};
    final String? speakerId = r?.speakerId;
    final String speaker = r?.speakerName ?? 'A member';
    final TextStyle? heading = text.titleSmall?.copyWith(fontWeight: FontWeight.w700);
    final TextStyle? muted = text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('People', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.md),
          if (speakerId != null) ...[
            Text('Speaking now', style: heading),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(_media.speakerMuted ? Icons.mic_off : Icons.mic, color: scheme.primary),
              title: Text('$speaker is speaking'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: _media.speakerMuted ? 'Unmute $speaker' : 'Mute $speaker',
                    icon: Icon(_media.speakerMuted ? Icons.volume_off : Icons.volume_up_outlined),
                    onPressed: _toggleSpeaker,
                  ),
                  TextButton(onPressed: () => _link?.lower(speakerId), child: Text('Stop $speaker')),
                ],
              ),
            ),
            const Divider(height: AppSpacing.lg),
          ],
          Text('Raised hands (${hands.length})', style: heading),
          const SizedBox(height: AppSpacing.xs),
          if (hands.isEmpty)
            Text('No hands raised.', style: muted)
          else
            for (final RaisedHand h in hands)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.back_hand_outlined),
                title: Text(h.name),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Let ${h.name} speak',
                      icon: const Icon(Icons.mic_none),
                      onPressed: () => _link?.accept(h.userId),
                    ),
                    IconButton(
                      tooltip: "Lower ${h.name}'s hand",
                      icon: const Icon(Icons.pan_tool_alt_outlined),
                      onPressed: () => _link?.lower(h.userId),
                    ),
                  ],
                ),
              ),
          const Divider(height: AppSpacing.lg),
          Text('In the class (${names.length})', style: heading),
          const SizedBox(height: AppSpacing.xs),
          if (names.isEmpty)
            Text('Nobody has joined yet.', style: muted)
          else
            for (final String n in names)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    CircleAvatar(radius: 14, child: Text(n.isEmpty ? '?' : n.characters.first.toUpperCase())),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(n, overflow: TextOverflow.ellipsis)),
                    if (n == r?.speakerName && speakerId != null) Icon(Icons.mic, size: 18, color: scheme.primary),
                    if (raised.contains(n)) const Icon(Icons.back_hand_outlined, size: 18),
                  ],
                ),
              ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Members see and hear you a few seconds late. When you let someone speak, you hear them on this PC '
            "straight away and so does everyone watching. Use headphones so their voice doesn't echo.",
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
