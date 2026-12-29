import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../features/live_production/data/radio_mic_broadcaster.dart';
import '../../../widgets/admin_status_chip.dart';
import 'class_broadcaster.dart';
import 'classroom_services.dart';
import 'live_class.dart';
import 'live_classes_panel.dart' show classTimeLabel;
import 'teacher_link.dart';

/// Opens the classroom for one class, full page over the admin.
Future<void> openClassroomWindow(BuildContext context, AdminLiveClass liveClass, String dayLabel) {
  return Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => ClassroomWindow(liveClass: liveClass, dayLabel: dayLabel),
  ));
}

enum _Phase { ready, starting, live, ended }

/// Where the teacher runs a live class: pick the camera and microphone, go
/// live, let raised hands speak one at a time, see who's here, end the class.
/// The video goes to our own relay (stream `class-…`); hands and the speaking
/// member's voice come through the class room on our media server.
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

  List<ClassCamera>? _cameras;
  List<RadioInput>? _mics;
  ClassCamera? _camera;
  RadioInput? _mic;
  bool _preview = true;

  _Phase _phase = _Phase.ready;
  TeacherClassState? _room;
  bool? _roomConnected;
  String? _error;

  /// The broadcast stopped by itself while the class was on, or the class
  /// was already on air when the classroom opened.
  late bool _dropped = widget.liveClass.status == AdminClassStatus.live;

  @override
  void initState() {
    super.initState();
    _link = _services.createLink(
      widget.liveClass.id,
      onState: (s) {
        if (mounted) setState(() => _room = s);
      },
      onAudio: (f) => _media.feed.push(f),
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
      await _media.start(camera: camera, mic: mic, rtmpUrl: target.rtmpUrl, wsUrl: target.wsUrl, preview: _preview);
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
      }
      return;
    }
    _link?.start();
    unawaited(_services.markStatus(widget.liveClass.id, AdminClassStatus.live).catchError((Object _) {}));
    if (mounted) {
      setState(() {
        _phase = _Phase.live;
        _dropped = false;
      });
    }
  }

  void _mediaEnded(String reason) {
    if (!mounted || _phase == _Phase.ended) return;
    setState(() {
      _phase = _Phase.ready;
      _dropped = true;
      _error = 'The broadcast stopped: $reason. Members are waiting; go live again to carry on.';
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
    _link?.end();
    unawaited(_services.markStatus(widget.liveClass.id, AdminClassStatus.ended).catchError((Object _) {}));
    await _media.stop();
  }

  bool get _onAir => _phase == _Phase.live || _phase == _Phase.starting;

  String get _statusLine {
    if (_phase == _Phase.starting) return 'Starting the camera…';
    if (_phase == _Phase.live) {
      final int n = _room?.attendees ?? 0;
      return 'Live · $n watching';
    }
    return (_room?.live ?? false) ? 'Paused · members are waiting' : 'Not live yet';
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
        ),
        body: _phase == _Phase.ended ? _ended(text, scheme) : _setup(text, scheme),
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

  Widget _setup(TextTheme text, ColorScheme scheme) {
    final bool loading = _cameras == null || _mics == null;
    final bool noCamera = !loading && _cameras!.isEmpty;
    final bool noMic = !loading && _mics!.isEmpty;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: ListView(
              children: [
                Row(
                  children: [
                    StatusChip(
                      _phase == _Phase.live ? 'On air' : 'Off air',
                      tone: _phase == _Phase.live ? ChipTone.live : ChipTone.neutral,
                      icon: _phase == _Phase.live ? Icons.sensors : null,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(_statusLine, style: text.titleSmall),
                  ],
                ),
                if (_roomConnected == false) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text('Reconnecting to the class room…', style: text.bodySmall?.copyWith(color: scheme.error)),
                ],
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('cam${_camera?.path}'),
                        initialValue: _camera?.path,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Camera'),
                        items: [
                          for (final ClassCamera cam in _cameras ?? const <ClassCamera>[])
                            DropdownMenuItem(value: cam.path, child: Text(cam.name, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: _onAir ? null : (p) => setState(() => _camera = _cameras!.firstWhere((x) => x.path == p)),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('mic${_mic?.id}'),
                        initialValue: _mic?.id,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Microphone'),
                        items: [
                          for (final RadioInput m in _mics ?? const <RadioInput>[])
                            DropdownMenuItem(value: m.id, child: Text(m.name, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: _onAir ? null : (id) => setState(() => _mic = _mics!.firstWhere((x) => x.id == id)),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh cameras and microphones',
                      icon: const Icon(Icons.refresh),
                      onPressed: _onAir || loading ? null : _loadDevices,
                    ),
                  ],
                ),
                if (noCamera || noMic) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    noCamera ? 'No camera found. Plug one in, then refresh.' : 'No microphone found. Plug one in, then refresh.',
                    style: TextStyle(color: scheme.error),
                  ),
                ],
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _preview,
                  onChanged: _onAir ? null : (v) => setState(() => _preview = v ?? true),
                  title: const Text('Show my camera in a window while live'),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    if (_phase == _Phase.live)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
                        icon: const Icon(Icons.stop_circle_outlined, size: 18),
                        label: const Text('End class'),
                        onPressed: _end,
                      )
                    else
                      FilledButton.icon(
                        icon: _phase == _Phase.starting
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.sensors, size: 18),
                        label: Text(_dropped ? 'Go live again' : 'Go live'),
                        onPressed: _phase == _Phase.ready && _camera != null && _mic != null ? _goLive : null,
                      ),
                    if (_phase != _Phase.live && (_dropped || (_room?.live ?? false))) ...[
                      const SizedBox(width: AppSpacing.sm),
                      OutlinedButton(onPressed: _end, child: const Text('End class')),
                    ],
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(_error!, style: TextStyle(color: scheme.error)),
                ],
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Members see and hear you a few seconds late. When you let someone speak, you hear them '
                  'on this PC straight away and so does everyone watching.',
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(flex: 2, child: _people(text, scheme)),
        ],
      ),
    );
  }

  Widget _people(TextTheme text, ColorScheme scheme) {
    final TeacherClassState? r = _room;
    final List<RaisedHand> hands = r?.hands ?? const [];
    final List<String> names = r?.names ?? const [];
    final String? speakerId = r?.speakerId;
    final String speaker = r?.speakerName ?? 'A member';
    return ListView(
      children: [
        if (speakerId != null) ...[
          Row(
            children: [
              Icon(Icons.mic, color: scheme.primary, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text('$speaker is speaking', style: text.titleSmall)),
              OutlinedButton(onPressed: () => _link?.lower(speakerId), child: Text('Stop $speaker')),
            ],
          ),
          const Divider(height: AppSpacing.xl),
        ],
        Text('Hands raised (${hands.length})', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSpacing.xs),
        if (hands.isEmpty)
          Text('No hands raised.', style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant))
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
        const Divider(height: AppSpacing.xl),
        Text("Who's here (${names.length})", style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSpacing.xs),
        if (names.isEmpty)
          Text('Nobody has joined yet.', style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant))
        else
          for (final String n in names) Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Text(n)),
      ],
    );
  }
}
