import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../features/radio_desk/data/radio_desk_protocol.dart';
import '../../../../features/radio_desk/presentation/providers/radio_desk_controller.dart';
import 'desk_meter.dart';
import 'strip_detail_sheet.dart';

const double faderMinDb = -60;
const double faderMaxDb = 10;

String presetLabel(DeskPreset preset) => switch (preset) {
  DeskPreset.studioMic => 'Studio mic',
  DeskPreset.laptopMic => 'Laptop mic',
  DeskPreset.mixerMainMix => 'Mixer main mix',
  DeskPreset.music => 'Music',
  DeskPreset.custom => 'Custom',
};

String dbLabel(double db) => db <= faderMinDb ? '-∞' : '${db > 0 ? '+' : ''}${db.toStringAsFixed(1)}';

String _playerLine(DeskStrip strip) {
  final DeskPlayer p = strip.player ?? const DeskPlayer();
  if (p.error != null) return p.error!;
  if (p.title.isNotEmpty) return p.title;
  return strip.isCart ? 'Jingles play here' : 'Play on desk from the Library';
}

String mmss(double seconds) {
  final int s = seconds.round();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// A vertical fader in dB, -60 to +10. Double-tap puts it back to 0 dB.
class DeskFader extends StatefulWidget {
  const DeskFader({required this.db, required this.onChanged, required this.label, super.key});

  final double db;
  final ValueChanged<double> onChanged;
  final String label;

  @override
  State<DeskFader> createState() => _DeskFaderState();
}

class _DeskFaderState extends State<DeskFader> {
  /// While dragging, the fader shows where the hand is, not the last echo
  /// from the engine.
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final double value = (_dragging ?? widget.db).clamp(faderMinDb, faderMaxDb);
    return GestureDetector(
      onDoubleTap: () {
        setState(() => _dragging = null);
        widget.onChanged(0);
      },
      child: RotatedBox(
        quarterTurns: 3,
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: AppColors.studioInk.withValues(alpha: 0.55),
            inactiveTrackColor: AppColors.studioGround,
            thumbColor: AppColors.studioInk,
            overlayColor: AppColors.studioInk.withValues(alpha: 0.12),
            thumbShape: const _FaderCap(),
            overlayShape: SliderComponentShape.noOverlay,
          ),
          child: Slider(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            value: value,
            min: faderMinDb,
            max: faderMaxDb,
            semanticFormatterCallback: (v) => '${widget.label} ${dbLabel(v)} dB',
            onChangeStart: (v) => setState(() => _dragging = v),
            onChanged: (v) {
              setState(() => _dragging = v);
              widget.onChanged(double.parse(v.toStringAsFixed(1)));
            },
            onChangeEnd: (v) => setState(() => _dragging = null),
          ),
        ),
      ),
    );
  }
}

/// A flat fader cap, wider than tall (drawn sideways: the slider is rotated).
class _FaderCap extends SliderComponentShape {
  const _FaderCap();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size(14, 30);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;
    final Rect cap = Rect.fromCenter(center: center, width: 14, height: 30);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(cap, const Radius.circular(3)), Paint()..color = AppColors.studioInk)
      ..drawLine(
        center.translate(0, -11),
        center.translate(0, 11),
        Paint()
          ..color = AppColors.studioGround
          ..strokeWidth = 2,
      );
  }
}

/// One input on the desk: name and preset, meter and fader, mute and
/// settings, and noise removal (or, on a player, its file and transport).
class ChannelStrip extends ConsumerWidget {
  const ChannelStrip({required this.strip, super.key});

  final DeskStrip strip;

  static const double width = 112;
  static const double playerWidth = 148;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final desk = ref.read(radioDeskControllerProvider.notifier);
    final StripSettings s = strip.settings;
    final bool connected = strip.status == DeskStripStatus.ok;
    final String name = strip.isCart ? 'Cart' : strip.name;

    return Container(
      width: strip.isPlayer ? playerWidth : width,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      decoration: BoxDecoration(
        color: AppColors.studioRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: s.mute ? AppColors.tallyProgram.withValues(alpha: 0.6) : AppColors.studioLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            name.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelMedium?.copyWith(
              color: AppColors.studioInk,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          Text(
            strip.isPlayer ? _playerLine(strip) : presetLabel(s.preset),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelSmall?.copyWith(
              color: strip.player?.error != null ? AppColors.studioWarn : AppColors.studioMuted,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: connected
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DeskMetersBuilder(
                        builder: (context, meters) {
                          final StripMeter? m = meters.strips[strip.id];
                          return DeskMeter(rmsDb: m?.rmsDb, peakDb: m?.peakDb, label: '$name level');
                        },
                      ),
                      Expanded(
                        child: DeskFader(
                          key: ValueKey('fader-${strip.id}'),
                          db: s.faderDb,
                          label: name,
                          onChanged: (db) => desk.updateStrip(strip.id, StripSettingsPatch(faderDb: db)),
                        ),
                      ),
                    ],
                  )
                : Tooltip(
                    message: strip.error ?? 'The input isn’t plugged in',
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.link_off, color: AppColors.studioWarn),
                        const SizedBox(height: 4),
                        Text('Disconnected', style: text.labelSmall?.copyWith(color: AppColors.studioWarn)),
                      ],
                    ),
                  ),
          ),
          Text(
            '${dbLabel(s.faderDb)} dB',
            textAlign: TextAlign.center,
            style: text.labelSmall?.copyWith(color: AppColors.studioMuted, fontFeatures: deskTabular),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: _StripButton(
                  tooltip: s.mute ? 'Unmute $name' : 'Mute $name',
                  selected: s.mute,
                  selectedColor: AppColors.tallyProgram,
                  onPressed: () => desk.updateStrip(strip.id, StripSettingsPatch(mute: !s.mute)),
                  child: const Text('M'),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _StripButton(
                  tooltip: 'Settings for $name',
                  onPressed: () => showStripDetail(context, strip.id),
                  child: const Icon(Icons.tune, size: 16),
                ),
              ),
              if (!strip.isPlayer) ...[
                const SizedBox(width: 4),
                Expanded(
                  child: _StripButton(
                    tooltip: s.denoise ? 'Noise removal is on. Turn it off' : 'Noise removal is off. Turn it on',
                    selected: s.denoise,
                    onPressed: () => desk.updateStrip(strip.id, StripSettingsPatch(denoise: !s.denoise)),
                    child: const Icon(Icons.auto_fix_high, size: 16),
                  ),
                ),
              ],
            ],
          ),
          if (strip.isPlayer) ...[const SizedBox(height: 4), _PlayerControls(strip: strip)],
        ],
      ),
    );
  }
}

class _StripButton extends StatelessWidget {
  const _StripButton({
    required this.tooltip,
    required this.onPressed,
    required this.child,
    this.selected = false,
    this.selectedColor = AppColors.railAccent,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final Widget child;
  final bool selected;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: SizedBox(
      height: 30,
      child: TextButton(
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 30),
          backgroundColor: selected ? selectedColor : AppColors.studioPanel,
          foregroundColor: selected ? AppColors.studioGround : AppColors.studioInk,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        onPressed: onPressed,
        child: child,
      ),
    ),
  );
}

/// A player strip's file: title, position, play or pause, loop.
class _PlayerControls extends ConsumerWidget {
  const _PlayerControls({required this.strip});

  final DeskStrip strip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final desk = ref.read(radioDeskControllerProvider.notifier);
    final DeskPlayer p = strip.player ?? const DeskPlayer();
    final bool loaded = p.title.isNotEmpty && p.error == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 24,
          child: Row(
            children: [
              SizedBox.square(
                dimension: 24,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                  tooltip: p.playing ? 'Pause' : 'Play',
                  onPressed: loaded ? () => p.playing ? desk.playerPause(strip.id) : desk.playerPlay(strip.id) : null,
                  icon: Icon(p.playing ? Icons.pause : Icons.play_arrow, color: AppColors.studioInk),
                ),
              ),
              Expanded(
                child: DeskMetersBuilder(
                  builder: (context, meters) {
                    final double pos = meters.strips[strip.id]?.positionS ?? p.positionS;
                    final double? dur = p.durationS;
                    return Text(
                      loaded ? (dur == null ? mmss(pos) : '${mmss(pos)} / ${mmss(dur)}') : '',
                      textAlign: TextAlign.center,
                      style: text.labelSmall?.copyWith(color: AppColors.studioMuted, fontFeatures: deskTabular),
                    );
                  },
                ),
              ),
              if (!strip.isCart)
                SizedBox.square(
                  dimension: 24,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    iconSize: 16,
                    tooltip: p.loop ? 'Stop looping' : 'Loop (for a music bed)',
                    onPressed: () => desk.playerLoop(strip.id, loop: !p.loop),
                    icon: Icon(Icons.repeat, color: p.loop ? AppColors.railAccent : AppColors.studioMuted),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
