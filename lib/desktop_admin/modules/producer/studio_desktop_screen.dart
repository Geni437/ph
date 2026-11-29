import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/live_production/data/mixer_protocol.dart';
import '../../../features/live_production/presentation/providers/studio_controller.dart';

final Map<LogicalKeyboardKey, int> _digitKeys = {
  LogicalKeyboardKey.digit1: 1, LogicalKeyboardKey.numpad1: 1,
  LogicalKeyboardKey.digit2: 2, LogicalKeyboardKey.numpad2: 2,
  LogicalKeyboardKey.digit3: 3, LogicalKeyboardKey.numpad3: 3,
  LogicalKeyboardKey.digit4: 4, LogicalKeyboardKey.numpad4: 4,
  LogicalKeyboardKey.digit5: 5, LogicalKeyboardKey.numpad5: 5,
  LogicalKeyboardKey.digit6: 6, LogicalKeyboardKey.numpad6: 6,
  LogicalKeyboardKey.digit7: 7, LogicalKeyboardKey.numpad7: 7,
  LogicalKeyboardKey.digit8: 8, LogicalKeyboardKey.numpad8: 8,
  LogicalKeyboardKey.digit9: 9, LogicalKeyboardKey.numpad9: 9,
};

const Color _programRed = Color(0xFFD32F2F);
const Color _previewGreen = Color(0xFF2E7D32);

/// The producer's desk for live services: camera multiview, Preview/Program
/// monitors, transitions, lower-third, audio and Go Live. The video work
/// happens in `kingdom_mixer`; this screen only renders its `state` and sends
/// commands (mixer/PROTOCOL.md §2).
class StudioDesktopScreen extends ConsumerStatefulWidget {
  const StudioDesktopScreen({super.key});

  @override
  ConsumerState<StudioDesktopScreen> createState() => _StudioDesktopScreenState();
}

class _StudioDesktopScreenState extends ConsumerState<StudioDesktopScreen> {
  final FocusNode _focus = FocusNode(debugLabel: 'studio');
  int _autoMs = 800;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(studioControllerProvider.notifier).start());
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// Space = CUT, Enter = AUTO, 1-9 = preview that camera. Ignored while the
  /// operator is typing (e.g. a lower-third), so a space stays a space.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    // The focused context inside a text field is EditableText's own Focus, so
    // look up the tree too.
    final BuildContext? focused = FocusManager.instance.primaryFocus?.context;
    if (focused != null &&
        (focused.widget is EditableText || focused.findAncestorWidgetOfExactType<EditableText>() != null)) {
      return KeyEventResult.ignored;
    }

    final controller = ref.read(studioControllerProvider.notifier);
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.space) {
      controller.cut();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
      controller.auto(durationMs: _autoMs);
      return KeyEventResult.handled;
    }
    final int? digit = _digitKeys[key];
    if (digit != null) {
      final cameras = ref.read(studioControllerProvider).mixer?.cameras ?? const [];
      if (digit <= cameras.length) {
        controller.setPreview(cameras[digit - 1].deviceId);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(studioControllerProvider);

    ref
      ..listen(studioControllerProvider.select((s) => s.notice), (_, notice) {
        if (notice == null) return;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(notice)));
        ref.read(studioControllerProvider.notifier).clearNotice();
      })
      ..listen(studioControllerProvider.select((s) => s.pairing), (_, pairing) {
        if (pairing != null) unawaited(_showPairing(pairing));
      });

    final Widget body = switch (session.engine) {
      EngineStatus.notInstalled => _EngineProblem(
          title: 'Mixer engine not installed',
          message: session.engineMessage ?? '',
          onRetry: () => ref.read(studioControllerProvider.notifier).start(),
        ),
      EngineStatus.failed => _EngineProblem(
          title: 'Mixer engine stopped',
          message: session.engineMessage ?? '',
          onRetry: () => ref.read(studioControllerProvider.notifier).start(),
        ),
      _ when session.mixer == null => const _Starting(),
      _ => _Desk(
          session: session,
          autoMs: _autoMs,
          onAutoMsChanged: (ms) => setState(() => _autoMs = ms),
        ),
    };

    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: GestureDetector(
        // Clicking empty space returns focus here, so the shortcuts work again.
        onTap: _focus.requestFocus,
        behavior: HitTestBehavior.translucent,
        child: Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: body),
      ),
    );
  }

  Future<void> _showPairing(MixerPairing pairing) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _PairingDialog(pairing: pairing),
    );
    if (mounted) ref.read(studioControllerProvider.notifier).clearPairing();
  }
}

class _Starting extends StatelessWidget {
  const _Starting();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: AppSpacing.md),
          Text('Starting the mixer engine…'),
        ],
      ),
    );
  }
}

class _EngineProblem extends StatelessWidget {
  const _EngineProblem({required this.title, required this.message, required this.onRetry});

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: text.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            SelectableText(message, style: text.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _Desk extends ConsumerWidget {
  const _Desk({required this.session, required this.autoMs, required this.onAutoMsChanged});

  final StudioSession session;
  final int autoMs;
  final ValueChanged<int> onAutoMsChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MixerState mixer = session.mixer!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (session.engine != EngineStatus.connected)
          const _Banner('Reconnecting to the mixer engine…'),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _Monitor(
                            label: 'PREVIEW',
                            frameKey: 'preview',
                            color: _previewGreen,
                            caption: _cameraName(mixer, mixer.preview),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        _Transitions(
                          fadeToBlack: mixer.fadeToBlack,
                          autoMs: autoMs,
                          onAutoMsChanged: onAutoMsChanged,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _Monitor(
                            label: mixer.live.isOff ? 'PROGRAM' : 'PROGRAM · ON AIR',
                            frameKey: 'program',
                            color: _programRed,
                            caption: mixer.fadeToBlack ? 'Faded to black' : _cameraName(mixer, mixer.program),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Expanded(child: _Multiview(mixer: mixer)),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              SizedBox(width: 320, child: _SidePanel(session: session)),
            ],
          ),
        ),
      ],
    );
  }

  static String _cameraName(MixerState mixer, String? deviceId) {
    if (deviceId == null) return 'No camera';
    return mixer.cameras.where((c) => c.deviceId == deviceId).firstOrNull?.name ?? 'No camera';
  }
}

class _Banner extends StatelessWidget {
  const _Banner(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.sm),
      color: scheme.tertiaryContainer,
      child: Text(message, style: TextStyle(color: scheme.onTertiaryContainer)),
    );
  }
}

class _Monitor extends ConsumerWidget {
  const _Monitor({required this.label, required this.frameKey, required this.color, required this.caption});

  final String label;
  final String frameKey;
  final Color color;
  final String caption;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Uint8List? jpeg = ref.watch(studioFramesProvider.select((frames) => frames[frameKey]));
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              color: color,
              child: Text(label, style: text.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(caption, style: text.bodyMedium, overflow: TextOverflow.ellipsis)),
          ],
        ),
        const SizedBox(height: 4),
        DecoratedBox(
          decoration: BoxDecoration(border: Border.all(color: color, width: 3)),
          child: AspectRatio(aspectRatio: 16 / 9, child: _Picture(jpeg: jpeg)),
        ),
      ],
    );
  }
}

/// A monitor: the engine's JPEG frames shown as video. Each frame is decoded
/// straight to a [ui.Image] (no ImageCache churn at 30 fps); if frames arrive
/// faster than they decode, only the newest waiting one is decoded next.
class _Picture extends StatefulWidget {
  const _Picture({required this.jpeg});

  final Uint8List? jpeg;

  @override
  State<_Picture> createState() => _PictureState();
}

class _PictureState extends State<_Picture> {
  ui.Image? _image;
  Uint8List? _pending;
  bool _decoding = false;

  @override
  void initState() {
    super.initState();
    _queue(widget.jpeg);
  }

  @override
  void didUpdateWidget(_Picture old) {
    super.didUpdateWidget(old);
    if (!identical(old.jpeg, widget.jpeg)) _queue(widget.jpeg);
  }

  void _queue(Uint8List? bytes) {
    if (bytes == null) return;
    _pending = bytes;
    if (!_decoding) unawaited(_drain());
  }

  Future<void> _drain() async {
    _decoding = true;
    while (_pending != null && mounted) {
      final Uint8List bytes = _pending!;
      _pending = null;
      try {
        final ui.Codec codec = await ui.instantiateImageCodec(bytes);
        final ui.FrameInfo frame = await codec.getNextFrame();
        codec.dispose();
        if (!mounted) {
          frame.image.dispose();
          break;
        }
        final ui.Image? old = _image;
        setState(() => _image = frame.image);
        old?.dispose();
      } on Exception {
        // A corrupt frame: keep showing the last good one.
      }
    }
    _decoding = false;
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui.Image? image = _image;
    return ColoredBox(
      color: Colors.black,
      child: image == null
          ? const Center(child: Text('No picture', style: TextStyle(color: Colors.white54)))
          : RawImage(image: image, fit: BoxFit.contain),
    );
  }
}

class _Transitions extends ConsumerWidget {
  const _Transitions({required this.fadeToBlack, required this.autoMs, required this.onAutoMsChanged});

  final bool fadeToBlack;
  final int autoMs;
  final ValueChanged<int> onAutoMsChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(studioControllerProvider.notifier);
    final TextTheme text = Theme.of(context).textTheme;
    return SizedBox(
      width: 132,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _programRed, minimumSize: const Size(0, 52)),
            onPressed: controller.cut,
            child: const Text('CUT'),
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton.tonal(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
            onPressed: () => controller.auto(durationMs: autoMs),
            child: const Text('AUTO'),
          ),
          DropdownButton<int>(
            value: autoMs,
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: 300, child: Text('0.3 s fade')),
              DropdownMenuItem(value: 800, child: Text('0.8 s fade')),
              DropdownMenuItem(value: 1500, child: Text('1.5 s fade')),
            ],
            onChanged: (ms) => onAutoMsChanged(ms!),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: fadeToBlack ? Colors.black : null,
              foregroundColor: fadeToBlack ? Colors.white : null,
            ),
            onPressed: () => controller.fadeToBlack(on: !fadeToBlack),
            child: Text(fadeToBlack ? 'UN-FADE' : 'FADE TO BLACK', textAlign: TextAlign.center),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Space: CUT\nEnter: AUTO\n1–9: preview', style: text.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _Multiview extends ConsumerWidget {
  const _Multiview({required this.mixer});

  final MixerState mixer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (mixer.cameras.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No cameras yet', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            const Text('Use "Add camera" and scan the code with the Awaken Camera app on a phone.'),
          ],
        ),
      );
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.15,
      ),
      itemCount: mixer.cameras.length,
      itemBuilder: (context, index) => _CameraTile(
        number: index + 1,
        camera: mixer.cameras[index],
        isProgram: mixer.cameras[index].deviceId == mixer.program,
        isPreview: mixer.cameras[index].deviceId == mixer.preview,
      ),
    );
  }
}

class _CameraTile extends ConsumerWidget {
  const _CameraTile({required this.number, required this.camera, required this.isProgram, required this.isPreview});

  final int number;
  final MixerCamera camera;
  final bool isProgram;
  final bool isPreview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Uint8List? jpeg = ref.watch(studioFramesProvider.select((frames) => frames[camera.deviceId]));
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Color border = isProgram
        ? _programRed
        : isPreview
            ? _previewGreen
            : scheme.outlineVariant;
    final String details = [
      if (!camera.connected) 'Disconnected',
      if (camera.batteryPct != null) '${camera.batteryPct}%',
      if (camera.tempC != null) '${camera.tempC!.toStringAsFixed(0)}°C',
      if (camera.tier == 'high') 'HQ' else 'LQ',
    ].join(' · ');
    // -60 dB (silence) .. 0 dB (full scale).
    final double level = (((camera.audioLevelDb ?? -60) + 60) / 60).clamp(0, 1);

    return Opacity(
      opacity: camera.connected ? 1 : 0.5,
      child: InkWell(
        onTap: () => ref.read(studioControllerProvider.notifier).setPreview(camera.deviceId),
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border.all(color: border, width: isProgram || isPreview ? 3 : 1)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _Picture(jpeg: jpeg),
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        color: Colors.black54,
                        child: Text('$number', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
              ),
              LinearProgressIndicator(value: level, minHeight: 4),
              Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(camera.name, style: text.bodyMedium, overflow: TextOverflow.ellipsis),
                    Text(details, style: text.bodySmall, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidePanel extends ConsumerStatefulWidget {
  const _SidePanel({required this.session});

  final StudioSession session;

  @override
  ConsumerState<_SidePanel> createState() => _SidePanelState();
}

class _SidePanelState extends ConsumerState<_SidePanel> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _subtitle = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    super.dispose();
  }

  Future<void> _addCamera(int count) async {
    final controller = TextEditingController(text: 'Camera ${count + 1}');
    final String? name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add camera'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Camera name'),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Create pairing code'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.trim().isNotEmpty) {
      ref.read(studioControllerProvider.notifier).pairDevice(name.trim());
    }
  }

  Future<void> _stop() async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Stop the live stream?',
      message: 'Members, Facebook and YouTube will stop receiving the programme.',
      confirmLabel: 'Stop',
      isDestructive: true,
    );
    if (confirmed) await ref.read(studioControllerProvider.notifier).stopLive();
  }

  @override
  Widget build(BuildContext context) {
    final StudioSession session = widget.session;
    final MixerState mixer = session.mixer!;
    final controller = ref.read(studioControllerProvider.notifier);
    final TextTheme text = Theme.of(context).textTheme;
    final bool live = !mixer.live.isOff;
    final int presetIndex = outputPresets.indexWhere((p) => p.output.sameAs(mixer.output));

    return ListView(
      children: [
        _GoLiveCard(
          live: mixer.live,
          requesting: session.requestingLive,
          onGoLive: controller.goLive,
          onStop: _stop,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Output quality', style: text.titleSmall),
        DropdownButtonFormField<int>(
          isExpanded: true,
          initialValue: presetIndex < 0 ? null : presetIndex,
          hint: Text('${mixer.output.width}x${mixer.output.height} · ${mixer.output.videoKbps}k'),
          decoration: InputDecoration(
            helperText: live ? 'Stop the stream to change quality.' : 'Use the home-link preset until the server moves to church.',
          ),
          items: [
            for (int i = 0; i < outputPresets.length; i++)
              DropdownMenuItem(value: i, child: Text(outputPresets[i].label)),
          ],
          onChanged: live ? null : (i) => controller.output(outputPresets[i!].output),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Audio', style: text.titleSmall),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: mixer.audioSource,
          items: [
            const DropdownMenuItem(value: 'program', child: Text('Follow the program camera')),
            for (final camera in mixer.cameras)
              DropdownMenuItem(value: camera.deviceId, child: Text('Always ${camera.name}')),
            const DropdownMenuItem(value: 'none', child: Text('Muted')),
          ],
          onChanged: (source) => controller.audio(source: source!),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Lower third', style: text.titleSmall),
        TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title, e.g. Pastor John')),
        TextField(controller: _subtitle, decoration: const InputDecoration(labelText: 'Subtitle, e.g. Sunday Service')),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () => controller.lowerThird(
                  visible: true,
                  title: _title.text.trim(),
                  subtitle: _subtitle.text.trim(),
                ),
                child: Text(mixer.lowerThirdVisible ? 'Update' : 'Show'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: mixer.lowerThirdVisible
                    ? () => controller.lowerThird(
                          visible: false,
                          title: mixer.lowerThirdTitle,
                          subtitle: mixer.lowerThirdSubtitle,
                        )
                    : null,
                child: const Text('Hide'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Cameras', style: text.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
          icon: const Icon(Icons.qr_code_2),
          label: const Text('Add camera'),
          onPressed: () => _addCamera(mixer.cameras.length),
        ),
        if (mixer.encoder != null || mixer.cpuPct != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Engine: ${mixer.encoder ?? '?'} encoder'
            '${mixer.cpuPct == null ? '' : ' · CPU ${mixer.cpuPct!.toStringAsFixed(0)}%'}',
            style: text.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _GoLiveCard extends StatelessWidget {
  const _GoLiveCard({required this.live, required this.requesting, required this.onGoLive, required this.onStop});

  final MixerLive live;
  final bool requesting;
  final VoidCallback onGoLive;
  final VoidCallback onStop;

  static String _elapsed(int ms) {
    final Duration d = Duration(milliseconds: ms);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String status = switch (live.state) {
      'live' => 'LIVE · ${_elapsed(live.sinceMs)} · ${live.kbps} kbps'
          '${live.droppedFrames > 0 ? ' · ${live.droppedFrames} dropped' : ''}',
      'connecting' => 'Connecting to the server…',
      'reconnecting' => 'Reconnecting to the server…',
      _ => 'Not live',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (live.isOff)
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: _programRed, minimumSize: const Size(0, 64)),
            icon: requesting
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.sensors),
            label: const Text('GO LIVE'),
            onPressed: requesting ? null : onGoLive,
          )
        else
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 64),
              foregroundColor: _programRed,
              side: const BorderSide(color: _programRed, width: 2),
            ),
            icon: const Icon(Icons.stop_circle_outlined),
            label: const Text('STOP'),
            onPressed: onStop,
          ),
        const SizedBox(height: AppSpacing.xs),
        Text(status, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
      ],
    );
  }
}

class _PairingDialog extends StatelessWidget {
  const _PairingDialog({required this.pairing});

  final MixerPairing pairing;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Pair "${pairing.name}"'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ColoredBox(
              color: Colors.white,
              child: QrImageView(data: pairing.url, size: 240),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'On the phone, open Awaken Camera, tap "Scan pairing code" and point it at this code. '
              'The phone must be on the same Wi-Fi as this computer.',
            ),
            const SizedBox(height: AppSpacing.sm),
            SelectableText(pairing.url, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
      ],
    );
  }
}
