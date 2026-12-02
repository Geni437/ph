import 'dart:async';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theming/app_colors.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/live_production/data/mixer_protocol.dart';
import '../../../features/live_production/presentation/providers/studio_controller.dart';

part 'studio_graphics_panel.dart';

final Map<LogicalKeyboardKey, int> _digitKeys = {
  LogicalKeyboardKey.digit1: 1,
  LogicalKeyboardKey.numpad1: 1,
  LogicalKeyboardKey.digit2: 2,
  LogicalKeyboardKey.numpad2: 2,
  LogicalKeyboardKey.digit3: 3,
  LogicalKeyboardKey.numpad3: 3,
  LogicalKeyboardKey.digit4: 4,
  LogicalKeyboardKey.numpad4: 4,
  LogicalKeyboardKey.digit5: 5,
  LogicalKeyboardKey.numpad5: 5,
  LogicalKeyboardKey.digit6: 6,
  LogicalKeyboardKey.numpad6: 6,
  LogicalKeyboardKey.digit7: 7,
  LogicalKeyboardKey.numpad7: 7,
  LogicalKeyboardKey.digit8: 8,
  LogicalKeyboardKey.numpad8: 8,
  LogicalKeyboardKey.digit9: 9,
  LogicalKeyboardKey.numpad9: 9,
};

const Color _pgm = AppColors.tallyProgram;
const Color _pvw = AppColors.tallyPreview;

/// The control room is always dark, whatever the app theme: it's used in a
/// dim booth during the service, where a bright screen glares and pictures
/// are judged against black.
ThemeData _controlRoomTheme(ThemeData base) {
  final ColorScheme scheme = base.colorScheme.copyWith(
    brightness: Brightness.dark,
    surface: AppColors.studioPanel,
    onSurface: AppColors.studioInk,
    onSurfaceVariant: AppColors.studioMuted,
    surfaceContainerLowest: AppColors.studioGround,
    surfaceContainerLow: AppColors.studioPanel,
    surfaceContainer: AppColors.studioPanel,
    surfaceContainerHigh: AppColors.studioRaised,
    surfaceContainerHighest: AppColors.studioRaised,
    outline: AppColors.studioMuted,
    outlineVariant: AppColors.studioLine,
    primary: AppColors.railAccent,
    onPrimary: AppColors.studioGround,
    secondary: AppColors.studioInk,
    error: _pgm,
  );
  return base.copyWith(
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.studioGround,
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.studioInk,
      displayColor: AppColors.studioInk,
    ),
    iconTheme: const IconThemeData(color: AppColors.studioMuted),
    dividerColor: AppColors.studioLine,
    inputDecorationTheme: const InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: AppColors.studioRaised,
      labelStyle: TextStyle(color: AppColors.studioMuted),
      hintStyle: TextStyle(color: AppColors.studioMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.studioLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.studioLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.railAccent, width: 1.5),
      ),
    ),
  );
}

/// The producer's control room for live services: status bar with Go Live,
/// Preview / transitions / Program, the camera multiview, and the console
/// (lower third, audio, output). Video work happens in `kingdom_mixer`; this
/// screen renders its `state` and sends commands (mixer/PROTOCOL.md §2).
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
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text(notice)));
        ref.read(studioControllerProvider.notifier).clearNotice();
      })
      ..listen(studioControllerProvider.select((s) => s.pairing), (_, pairing) {
        if (pairing != null) unawaited(_showPairing(pairing));
      });

    final Widget body = switch (session.engine) {
      EngineStatus.notInstalled => _EngineProblem(
        title: 'The mixer engine isn’t installed',
        message: session.engineMessage ?? '',
        onRetry: () => ref.read(studioControllerProvider.notifier).start(),
      ),
      EngineStatus.failed => _EngineProblem(
        title: 'The mixer engine stopped',
        message: session.engineMessage ?? '',
        onRetry: () => ref.read(studioControllerProvider.notifier).start(),
      ),
      _ when session.mixer == null => const _Starting(),
      _ => _ControlRoom(
        session: session,
        autoMs: _autoMs,
        onAutoMsChanged: (ms) => setState(() => _autoMs = ms),
      ),
    };

    return Theme(
      data: _controlRoomTheme(Theme.of(context)),
      child: ColoredBox(
        color: AppColors.studioGround,
        child: Focus(
          focusNode: _focus,
          autofocus: true,
          onKeyEvent: _onKey,
          child: GestureDetector(
            // Clicking empty space returns focus here, so the shortcuts work again.
            onTap: _focus.requestFocus,
            behavior: HitTestBehavior.translucent,
            child: body,
          ),
        ),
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
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.railAccent,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Starting the mixer engine…',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _EngineProblem extends StatelessWidget {
  const _EngineProblem({
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: _Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.studioWarn,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      title,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              SelectableText(
                message,
                style: text.bodyMedium?.copyWith(color: AppColors.studioMuted),
              ),
              const SizedBox(height: AppSpacing.lg),
              _ConsoleButton(
                label: 'Try again',
                icon: Icons.refresh,
                onPressed: onRetry,
                filled: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layout

class _ControlRoom extends StatelessWidget {
  const _ControlRoom({
    required this.session,
    required this.autoMs,
    required this.onAutoMsChanged,
  });

  final StudioSession session;
  final int autoMs;
  final ValueChanged<int> onAutoMsChanged;

  static String cameraName(MixerState mixer, String? deviceId) {
    if (deviceId == null) return 'No camera selected';
    return mixer.cameras.where((c) => c.deviceId == deviceId).firstOrNull?.name ?? 'No camera selected';
  }

  @override
  Widget build(BuildContext context) {
    final MixerState mixer = session.mixer!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StatusBar(session: session),
        if (session.engine != EngineStatus.connected) const _Notice('Reconnecting to the mixer engine…'),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Preview | transitions | Program: the biggest things on screen.
                Expanded(
                  flex: 7,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _Monitor(
                          tally: 'PVW',
                          color: _pvw,
                          frameKey: 'preview',
                          caption: cameraName(mixer, mixer.preview),
                          hasSource: mixer.preview != null,
                          live: false,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      _TransitionColumn(
                        fadeToBlack: mixer.fadeToBlack,
                        autoMs: autoMs,
                        onAutoMsChanged: onAutoMsChanged,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _Monitor(
                          tally: 'PGM',
                          color: _pgm,
                          frameKey: 'program',
                          caption: mixer.fadeToBlack ? 'Faded to black' : cameraName(mixer, mixer.program),
                          // Faded to black is a deliberate black picture, not a missing one.
                          hasSource: mixer.program != null || mixer.fadeToBlack,
                          live: !mixer.live.isOff,
                          lowerThird: mixer.lowerThirdVisible
                              ? (mixer.lowerThirdTitle, mixer.lowerThirdSubtitle)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(flex: 3, child: _Multiview(mixer: mixer)),
                const SizedBox(height: AppSpacing.md),
                SizedBox(height: 212, child: _Console(session: session)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.title});

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.studioPanel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.studioLine),
      ),
      child: title == null
          ? child
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.studioMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(child: child),
              ],
            ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      color: AppColors.studioWarn.withValues(alpha: 0.14),
      child: Row(
        children: [
          const Icon(Icons.sync, size: 16, color: AppColors.studioWarn),
          const SizedBox(width: AppSpacing.sm),
          Text(
            message,
            style: const TextStyle(
              color: AppColors.studioWarn,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status bar: on-air timecode, stream health, engine, and the main action.

class _StatusBar extends ConsumerWidget {
  const _StatusBar({required this.session});

  final StudioSession session;

  static String _timecode(int ms) {
    final Duration d = Duration(milliseconds: ms);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  Future<void> _stop(BuildContext context, WidgetRef ref) async {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final MixerState mixer = session.mixer!;
    final MixerLive live = mixer.live;
    final TextTheme text = Theme.of(context).textTheme;
    final bool isLive = live.state == 'live';
    final bool connecting = live.state == 'connecting' || live.state == 'reconnecting';
    final Color stateColor = isLive ? _pgm : (connecting ? AppColors.studioWarn : AppColors.studioMuted);
    final String stateLabel = isLive
        ? 'ON AIR'
        : (connecting ? (live.state == 'connecting' ? 'CONNECTING' : 'RECONNECTING') : 'OFF AIR');
    const TextStyle tabular = TextStyle(
      fontFeatures: [FontFeature.tabularFigures()],
    );

    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.studioPanel,
        border: Border(bottom: BorderSide(color: AppColors.studioLine)),
      ),
      child: Row(
        children: [
          // The tally lamp and timecode: the one thing readable from across the booth.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isLive ? _pgm : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: stateColor, width: 1.5),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 10,
                  color: isLive ? Colors.white : stateColor,
                ),
                const SizedBox(width: 8),
                Text(
                  stateLabel,
                  style: text.labelLarge?.copyWith(
                    color: isLive ? Colors.white : stateColor,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            _timecode(isLive ? live.sinceMs : 0),
            style: text.headlineSmall
                ?.merge(tabular)
                .copyWith(
                  fontWeight: FontWeight.w700,
                  color: isLive ? AppColors.studioInk : AppColors.studioMuted,
                ),
          ),
          const SizedBox(width: AppSpacing.xl),
          // Stream health; scrolls sideways rather than squeezing Go Live on narrow windows.
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _Stat(
                    label: 'Bitrate',
                    value: isLive ? '${live.kbps} kbps' : '—',
                  ),
                  _Stat(
                    label: 'Dropped',
                    value: isLive ? '${live.droppedFrames}' : '—',
                    warn: live.droppedFrames > 0,
                  ),
                  _Stat(
                    label: 'Output',
                    value: '${mixer.output.height}p · ${mixer.output.videoKbps}k',
                  ),
                  _Stat(
                    label: 'Engine',
                    value:
                        '${(mixer.encoder ?? '?').toUpperCase()}${mixer.cpuPct == null ? '' : ' · ${mixer.cpuPct!.toStringAsFixed(0)}% CPU'}',
                  ),
                  _Stat(
                    label: 'Cameras',
                    value: '${mixer.cameras.where((c) => c.connected).length} of ${mixer.cameras.length}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          SizedBox(
            height: 48,
            width: 168,
            child: live.isOff
                ? FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _pgm,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    icon: session.requestingLive
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.sensors),
                    label: const Text('Go live'),
                    onPressed: session.requestingLive ? null : ref.read(studioControllerProvider.notifier).goLive,
                  )
                : OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _pgm,
                      side: const BorderSide(color: _pgm, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const Text('Stop stream'),
                    onPressed: () => _stop(context, ref),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.warn = false});

  final String label;
  final String value;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.bodySmall?.copyWith(color: AppColors.studioMuted),
          ),
          Text(
            value,
            style: text.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: warn ? AppColors.studioWarn : AppColors.studioInk,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Monitors

class _Monitor extends ConsumerWidget {
  const _Monitor({
    required this.tally,
    required this.color,
    required this.frameKey,
    required this.caption,
    required this.hasSource,
    required this.live,
    this.lowerThird,
  });

  final String tally;

  /// False when no camera is routed here: the monitor then says "No signal"
  /// like Preview does, rather than showing the engine's black frame.
  final bool hasSource;
  final Color color;
  final String frameKey;
  final String caption;
  final bool live;
  final (String, String)? lowerThird;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Uint8List? jpeg = ref.watch(
      studioFramesProvider.select((frames) => frames[frameKey]),
    );
    final TextTheme text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) {
        const double captionH = 36;
        final double w = (c.maxHeight - captionH) * 16 / 9 < c.maxWidth
            ? (c.maxHeight - captionH) * 16 / 9
            : c.maxWidth;
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: color, width: 3),
                          // The tally glow: the program monitor visibly "burns" while on air.
                          boxShadow: live
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.45),
                                    blurRadius: 18,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: _Picture(key: ValueKey(hasSource), jpeg: hasSource ? jpeg : null),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        tally,
                        style: text.labelMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        caption,
                        style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (lowerThird != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.railAccent),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Lower third on',
                          style: text.labelSmall?.copyWith(
                            color: AppColors.railAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A monitor: the engine's JPEG frames shown as video. Each frame is decoded
/// straight to a [ui.Image] (no ImageCache churn at 30 fps); if frames arrive
/// faster than they decode, only the newest waiting one is decoded next.
class _Picture extends StatefulWidget {
  const _Picture({required this.jpeg, this.compact = false, this.placeholder = true, super.key});

  final Uint8List? jpeg;

  /// False when the caller draws its own "why there's no picture" overlay.
  final bool placeholder;

  /// Small tiles show only the icon; their own label says what's wrong.
  final bool compact;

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
          ? !widget.placeholder
                ? const SizedBox.shrink()
                : Center(
                    child: widget.compact
                        ? const Icon(Icons.videocam_off_outlined, color: AppColors.studioLine, size: 22)
                        : const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.videocam_off_outlined, color: AppColors.studioLine, size: 28),
                              SizedBox(height: 6),
                              Text('No signal', style: TextStyle(color: AppColors.studioMuted)),
                            ],
                          ),
                  )
          : RawImage(image: image, fit: BoxFit.contain),
    );
  }
}

// ---------------------------------------------------------------------------
// Transitions: the column between the monitors, like a switcher's T-bar area.

class _TransitionColumn extends ConsumerWidget {
  const _TransitionColumn({
    required this.fadeToBlack,
    required this.autoMs,
    required this.onAutoMsChanged,
  });

  final bool fadeToBlack;
  final int autoMs;
  final ValueChanged<int> onAutoMsChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(studioControllerProvider.notifier);
    final TextTheme text = Theme.of(context).textTheme;
    return SizedBox(
      width: 148,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SwitcherKey(
            label: 'CUT',
            hint: 'Space',
            color: _pgm,
            onPressed: controller.cut,
            tall: true,
          ),
          const SizedBox(height: AppSpacing.sm),
          _SwitcherKey(
            label: 'AUTO',
            hint: 'Enter',
            color: AppColors.railAccent,
            onPressed: () => controller.auto(durationMs: autoMs),
            tall: true,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Fade length',
            style: text.bodySmall?.copyWith(color: AppColors.studioMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          SegmentedButton<int>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              backgroundColor: AppColors.studioRaised,
              foregroundColor: AppColors.studioMuted,
              selectedBackgroundColor: AppColors.railAccent,
              selectedForegroundColor: AppColors.studioGround,
              side: const BorderSide(color: AppColors.studioLine),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            ),
            segments: const [
              ButtonSegment(value: 300, label: Text('0.3')),
              ButtonSegment(value: 800, label: Text('0.8')),
              ButtonSegment(value: 1500, label: Text('1.5')),
            ],
            selected: {autoMs},
            onSelectionChanged: (s) => onAutoMsChanged(s.first),
          ),
          const SizedBox(height: AppSpacing.md),
          _SwitcherKey(
            label: fadeToBlack ? 'UNFADE' : 'FTB',
            hint: 'Fade to black',
            color: fadeToBlack ? AppColors.studioWarn : AppColors.studioMuted,
            active: fadeToBlack,
            onPressed: () => controller.fadeToBlack(on: !fadeToBlack),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '1–9 picks Preview',
            style: text.bodySmall?.copyWith(color: AppColors.studioMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// A hardware-switcher style key: dark cap, coloured legend, lit when active.
class _SwitcherKey extends StatefulWidget {
  const _SwitcherKey({
    required this.label,
    required this.hint,
    required this.color,
    required this.onPressed,
    this.tall = false,
    this.active = false,
  });

  final String label;
  final String hint;
  final Color color;
  final VoidCallback onPressed;
  final bool tall;
  final bool active;

  @override
  State<_SwitcherKey> createState() => _SwitcherKeyState();
}

class _SwitcherKeyState extends State<_SwitcherKey> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final bool lit = widget.active || _down;
    return Tooltip(
      message: widget.hint,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) {
            setState(() => _down = false);
            widget.onPressed();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            height: widget.tall ? 56 : 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: lit ? widget.color : AppColors.studioRaised,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: widget.color, width: 1.5),
              boxShadow: lit
                  ? [
                      BoxShadow(
                        color: widget.color.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              widget.label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: lit ? AppColors.studioGround : widget.color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Multiview

class _Multiview extends ConsumerWidget {
  const _Multiview({required this.mixer});

  final MixerState mixer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    if (mixer.cameras.isEmpty) {
      return _Panel(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.phone_android,
                color: AppColors.studioMuted,
                size: 32,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'No cameras yet',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Add a phone camera, or a USB camera or capture card plugged into this PC, from Cameras below.',
                style: text.bodyMedium?.copyWith(color: AppColors.studioMuted),
              ),
            ],
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        // One row of tiles sized to the height available; scroll sideways past ~6.
        final double tileH = c.maxHeight;
        final double tileW = (tileH - 44) * 16 / 9;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: mixer.cameras.length,
          separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.md),
          itemBuilder: (context, index) => SizedBox(
            width: tileW.clamp(160, 420),
            child: _CameraTile(
              number: index + 1,
              camera: mixer.cameras[index],
              isProgram: mixer.cameras[index].deviceId == mixer.program,
              isPreview: mixer.cameras[index].deviceId == mixer.preview,
            ),
          ),
        );
      },
    );
  }
}

class _CameraTile extends ConsumerWidget {
  const _CameraTile({
    required this.number,
    required this.camera,
    required this.isProgram,
    required this.isPreview,
  });

  final int number;
  final MixerCamera camera;
  final bool isProgram;
  final bool isPreview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Uint8List? jpeg = ref.watch(
      studioFramesProvider.select((frames) => frames[camera.deviceId]),
    );
    final TextTheme text = Theme.of(context).textTheme;
    final Color edge = isProgram ? _pgm : (isPreview ? _pvw : AppColors.studioLine);
    final bool hot = (camera.tempC ?? 0) >= 42;
    final bool lowBattery = (camera.batteryPct ?? 100) <= 15;
    // -60 dB (silence) .. 0 dB (full scale).
    final double level = (((camera.audioLevelDb ?? -60) + 60) / 60).clamp(0, 1);

    return Opacity(
      opacity: camera.connected ? 1 : 0.55,
      child: Material(
        color: AppColors.studioPanel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: edge,
            width: isProgram || isPreview ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => ref.read(studioControllerProvider.notifier).setPreview(camera.deviceId),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _Picture(jpeg: jpeg, compact: true, placeholder: camera.connected),
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isProgram || isPreview ? edge : Colors.black54,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '$number',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    // One centred message, not the no-signal icon behind it.
                    if (!camera.connected)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                camera.isLocal ? Icons.usb_off : Icons.link_off,
                                color: AppColors.studioWarn,
                                size: 20,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                camera.isLocal ? (camera.error ?? 'Starting…') : 'Disconnected',
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.studioWarn, fontWeight: FontWeight.w700),
                              ),
                              if (camera.isLocal && camera.error != null)
                                const Text(
                                  'Plug it back in; it reconnects by itself.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppColors.studioMuted, fontSize: 11),
                                ),
                            ],
                          ),
                        ),
                      ),
                    // Audio meter on the right edge: green, amber near clipping.
                    Positioned(
                      right: 4,
                      top: 6,
                      bottom: 6,
                      width: 5,
                      child: _Meter(level: level),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 40,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          camera.name,
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (camera.batteryPct != null) ...[
                        Icon(
                          lowBattery ? Icons.battery_alert : Icons.battery_std,
                          size: 14,
                          color: lowBattery ? AppColors.studioWarn : AppColors.studioMuted,
                        ),
                        Text(
                          '${camera.batteryPct}%',
                          style: text.bodySmall?.copyWith(
                            color: lowBattery ? AppColors.studioWarn : AppColors.studioMuted,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (camera.tempC != null) ...[
                        Text(
                          '${camera.tempC!.toStringAsFixed(0)}°',
                          style: text.bodySmall?.copyWith(
                            color: hot ? AppColors.studioWarn : AppColors.studioMuted,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      if (camera.isLocal) ...[
                        Text(
                          'USB',
                          style: text.labelSmall?.copyWith(
                            color: AppColors.studioMuted,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove ${camera.name}',
                          visualDensity: VisualDensity.compact,
                          iconSize: 16,
                          color: AppColors.studioMuted,
                          icon: const Icon(Icons.close),
                          onPressed: () => _confirmRemove(context, ref),
                        ),
                      ] else
                        Text(
                          camera.tier == 'high' ? 'HQ' : 'LQ',
                          style: text.labelSmall?.copyWith(
                            color: camera.tier == 'high' ? AppColors.railAccent : AppColors.studioMuted,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension on _CameraTile {
  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final bool? remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove “${camera.name}”?'),
        content: Text(
          isProgram
              ? 'It is on Program now; the output goes to black until you choose another camera.'
              : 'You can add it again from Cameras at any time.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Remove')),
        ],
      ),
    );
    if (remove ?? false) ref.read(studioControllerProvider.notifier).removeLocalCamera(camera.deviceId);
  }
}

/// Adds a USB camera or capture card on this PC: pick the video device and,
/// optionally, where its sound comes from (a capture card's own audio, a USB
/// microphone, or none), then name it.
class _LocalCameraDialog extends ConsumerStatefulWidget {
  const _LocalCameraDialog();

  @override
  ConsumerState<_LocalCameraDialog> createState() => _LocalCameraDialogState();
}

class _LocalCameraDialogState extends ConsumerState<_LocalCameraDialog> {
  final TextEditingController _name = TextEditingController();
  LocalCaptureDevice? _video;
  String? _audioId;
  bool _audioTouched = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// A capture card's sound device usually shares a word with its video
  /// device ("USB3 Video" / "Digital Audio Interface (USB3 Video)").
  String? _matchingAudio(LocalCaptureDevice video, List<LocalCaptureDevice> audio) {
    const generic = {'video', 'camera', 'usb', 'device', 'capture', 'audio', 'hd', 'the', 'and'};
    final Set<String> words = video.name
        .toLowerCase()
        .split(RegExp('[^a-z0-9]+'))
        .where((w) => w.length > 2 && !generic.contains(w))
        .toSet();
    for (final LocalCaptureDevice a in audio) {
      final String name = a.name.toLowerCase();
      if (words.any(name.contains)) return a.id;
    }
    return null;
  }

  void _pickVideo(LocalCaptureDevice video, LocalCaptureDevices devices) {
    setState(() {
      _video = video;
      _name.text = video.name.replaceAll(RegExp(r'\s*\(.*\)$'), '');
      if (!_audioTouched) _audioId = _matchingAudio(video, devices.audio);
    });
  }

  @override
  Widget build(BuildContext context) {
    final LocalCaptureDevices? devices = ref.watch(
      studioControllerProvider.select((s) => s.localDevices),
    );
    final List<String> taken = [
      for (final MixerCamera c in ref.watch(studioControllerProvider.select((s) => s.mixer?.cameras ?? const <MixerCamera>[])))
        if (c.isLocal) c.name,
    ];
    final TextTheme text = Theme.of(context).textTheme;
    if (devices != null && _video == null && devices.video.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _video == null) _pickVideo(devices.video.first, devices);
      });
    }

    return AlertDialog(
      title: const Text('Add a USB camera or capture card'),
      content: SizedBox(
        width: 440,
        child: devices == null
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Row(
                  children: [
                    SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 12),
                    Text('Looking for cameras on this PC…'),
                  ],
                ),
              )
            : devices.video.isEmpty
            ? Text(
                'No camera or capture card found. Plug it into this PC (a USB 3 port for capture cards), '
                'wait a few seconds, then try again.',
                style: text.bodyMedium,
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<LocalCaptureDevice>(
                    initialValue: _video,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Camera or capture card'),
                    items: [
                      for (final LocalCaptureDevice v in devices.video)
                        DropdownMenuItem(value: v, child: Text(v.name, overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (v) => v == null ? null : _pickVideo(v, devices),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String?>(
                    key: ValueKey(_video?.id),
                    initialValue: _audioId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Sound',
                      helperText: 'A capture card’s own sound is usually listed under the same name.',
                    ),
                    items: [
                      const DropdownMenuItem<String?>(child: Text('No sound from this camera')),
                      for (final LocalCaptureDevice a in devices.audio)
                        DropdownMenuItem<String?>(value: a.id, child: Text(a.name, overflow: TextOverflow.ellipsis)),
                    ],
                    onChanged: (id) => setState(() {
                      _audioId = id;
                      _audioTouched = true;
                    }),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Name, e.g. Pulpit or Wide'),
                  ),
                  if (taken.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Already added: ${taken.join(', ')}',
                      style: text.bodySmall?.copyWith(color: AppColors.studioMuted),
                    ),
                  ],
                ],
              ),
      ),
      actions: [
        if (devices != null)
          TextButton(
            onPressed: () {
              setState(() => _video = null);
              ref.read(studioControllerProvider.notifier).listLocalDevices();
            },
            child: const Text('Search again'),
          ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: _video == null
              ? null
              : () {
                  ref.read(studioControllerProvider.notifier).addLocalCamera(
                    name: _name.text.trim().isEmpty ? _video!.name : _name.text.trim(),
                    videoPath: _video!.id,
                    audioId: _audioId,
                  );
                  Navigator.of(context).pop();
                },
          child: const Text('Add camera'),
        ),
      ],
    );
  }
}

class _Meter extends StatelessWidget {
  const _Meter({required this.level});

  final double level;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: ColoredBox(
        color: Colors.black54,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: level,
            widthFactor: 1,
            child: ColoredBox(color: level > 0.9 ? AppColors.studioWarn : _pvw),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Console: graphics, audio, output, cameras.

class _Console extends ConsumerStatefulWidget {
  const _Console({required this.session});

  final StudioSession session;

  @override
  ConsumerState<_Console> createState() => _ConsoleState();
}

class _ConsoleState extends ConsumerState<_Console> {
  Future<void> _addCamera(int count) async {
    final controller = TextEditingController(text: 'Camera ${count + 1}');
    final String? name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a camera'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Camera name, e.g. Pulpit or Wide',
          ),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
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

  Future<void> _addLocalCamera() async {
    ref.read(studioControllerProvider.notifier).listLocalDevices();
    await showDialog<void>(
      context: context,
      builder: (context) => const _LocalCameraDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MixerState mixer = widget.session.mixer!;
    final controller = ref.read(studioControllerProvider.notifier);
    final bool live = !mixer.live.isOff;
    final int presetIndex = outputPresets.indexWhere(
      (p) => p.output.sameAs(mixer.output),
    );
    final TextTheme text = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 8, child: _GraphicsPanel(mixer: mixer)),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 3,
          child: _Panel(
            title: 'Audio',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  dropdownColor: AppColors.studioRaised,
                  initialValue: mixer.audioSource,
                  items: [
                    const DropdownMenuItem(
                      value: 'program',
                      child: Text('Follow the Program camera'),
                    ),
                    for (final camera in mixer.cameras)
                      DropdownMenuItem(
                        value: camera.deviceId,
                        child: Text('Always ${camera.name}'),
                      ),
                    const DropdownMenuItem(value: 'none', child: Text('Muted')),
                  ],
                  // Closed, the field shows a short name so it fits the panel;
                  // the open menu and the line below say the rest.
                  selectedItemBuilder: (context) => [
                    for (final String label in [
                      'Program camera',
                      for (final camera in mixer.cameras) camera.name,
                      'Muted',
                    ])
                      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                  onChanged: (source) => controller.audio(source: source!),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  switch (mixer.audioSource) {
                    'none' => 'The stream is silent.',
                    'program' => 'Sound follows whichever camera is on Program.',
                    _ => 'Sound always comes from this camera’s microphone.',
                  },
                  style: text.bodySmall?.copyWith(
                    color: mixer.audioSource == 'none' ? AppColors.studioWarn : AppColors.studioMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 3,
          child: _Panel(
            title: 'Output quality',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  dropdownColor: AppColors.studioRaised,
                  initialValue: presetIndex < 0 ? null : presetIndex,
                  hint: Text(
                    '${mixer.output.width}x${mixer.output.height} · ${mixer.output.videoKbps}k',
                  ),
                  items: [
                    for (int i = 0; i < outputPresets.length; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(outputPresets[i].label),
                      ),
                  ],
                  onChanged: live ? null : (i) => controller.output(outputPresets[i!].output),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  live
                      ? 'Stop the stream to change quality.'
                      : 'Use a Home link preset until the server moves to church.',
                  style: text.bodySmall?.copyWith(color: AppColors.studioMuted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        SizedBox(
          width: 190,
          child: _Panel(
            title: 'Cameras',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ConsoleButton(
                  label: 'Phone camera',
                  icon: Icons.qr_code_2,
                  filled: true,
                  onPressed: () => _addCamera(mixer.cameras.length),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ConsoleButton(
                  label: 'USB / capture card',
                  icon: Icons.videocam_outlined,
                  onPressed: _addLocalCamera,
                ),
                const SizedBox(height: AppSpacing.sm),
                Flexible(
                  child: Text(
                    'Phones scan a code in Awaken Camera. USB cameras and capture cards plug into this PC.',
                    overflow: TextOverflow.fade,
                    style: text.bodySmall?.copyWith(
                      color: AppColors.studioMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ConsoleButton extends StatelessWidget {
  const _ConsoleButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.filled = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final ButtonStyle style = filled
        ? FilledButton.styleFrom(
            backgroundColor: AppColors.railAccent,
            foregroundColor: AppColors.studioGround,
            disabledBackgroundColor: AppColors.studioRaised,
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          )
        : OutlinedButton.styleFrom(
            foregroundColor: AppColors.studioInk,
            side: const BorderSide(color: AppColors.studioLine),
            minimumSize: const Size(0, 40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          );
    final Widget child = icon == null
        ? Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );
    return filled
        ? FilledButton(style: style, onPressed: onPressed, child: child)
        : OutlinedButton(style: style, onPressed: onPressed, child: child);
  }
}

class _PairingDialog extends StatelessWidget {
  const _PairingDialog({required this.pairing});

  final MixerPairing pairing;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Pair “${pairing.name}”'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: QrImageView(data: pairing.url, size: 240),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'On the phone, open Awaken Camera, tap Scan QR code and point it at this code. '
              'The phone must be on the same Wi-Fi as this computer.',
            ),
            const SizedBox(height: AppSpacing.sm),
            SelectableText(
              pairing.url,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
