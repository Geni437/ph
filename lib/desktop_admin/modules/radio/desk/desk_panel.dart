import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../features/live_production/presentation/providers/radio_mic_controller.dart';
import '../../../../features/radio_desk/data/radio_desk_protocol.dart';
import '../../../../features/radio_desk/presentation/providers/radio_desk_controller.dart';
import 'add_input_dialog.dart';
import 'channel_strip.dart';
import 'desk_meter.dart';

/// The radio's sound desk: a strip per input and player, the master with
/// Go live, and the presenter's headphones. It runs before, between and after
/// broadcasts, so the presenter can sound-check off air.
class DeskPanel extends ConsumerWidget {
  const DeskPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final RadioDeskState desk = ref.watch(radioDeskControllerProvider);
    final controller = ref.read(radioDeskControllerProvider.notifier);
    final List<DeskStrip> strips = [
      ...desk.strips.where((s) => !s.isPlayer),
      ...desk.strips.where((s) => s.isPlayer && !s.isCart),
      ...desk.strips.where((s) => s.isCart),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.studioPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.studioLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.xs),
              child: Row(
                children: [
                  Text(
                    'DESK',
                    style: text.labelMedium?.copyWith(
                      color: AppColors.studioMuted,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: desk.engineRunning && desk.problem != null
                        ? Text(
                            desk.problem!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(color: AppColors.studioWarn),
                          )
                        : const SizedBox.shrink(),
                  ),
                  if (desk.engineRunning) ...[
                    _HeadphonesPicker(desk: desk),
                    TextButton.icon(
                      onPressed: () => showAddInputDialog(context),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add input'),
                    ),
                    TextButton.icon(
                      onPressed: controller.addPlayer,
                      icon: const Icon(Icons.library_music_outlined, size: 18),
                      label: const Text('Add player'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
              child: desk.engineRunning
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: strips.isEmpty
                              ? Center(
                                  child: Text(
                                    'Add the microphones or the sound mixer’s output with “Add input”.',
                                    style: text.bodyMedium?.copyWith(color: AppColors.studioMuted),
                                  ),
                                )
                              : Scrollbar(
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    padding: const EdgeInsets.only(bottom: 6),
                                    itemCount: strips.length,
                                    separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                                    itemBuilder: (context, i) =>
                                        ChannelStrip(key: ValueKey(strips[i].id), strip: strips[i]),
                                  ),
                                ),
                        ),
                        const VerticalDivider(width: AppSpacing.lg, color: AppColors.studioLine),
                        SizedBox(width: 312, child: _MasterSection(desk: desk)),
                      ],
                    )
                  : _DeskUnavailable(desk: desk),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeadphonesPicker extends ConsumerWidget {
  const _HeadphonesPicker({required this.desk});

  final RadioDeskState desk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final DeskMonitor monitor = desk.monitor;
    final bool known = desk.outputs.any((o) => o.id == monitor.deviceId);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: monitor.status == DeskMonitorStatus.error
              ? (monitor.error ?? 'The headphones stopped')
              : 'Where the presenter hears the desk',
          child: Icon(
            Icons.headphones,
            size: 18,
            color: monitor.status == DeskMonitorStatus.error ? AppColors.studioWarn : AppColors.studioMuted,
          ),
        ),
        const SizedBox(width: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: DropdownButton<String?>(
            value: known ? monitor.deviceId : null,
            isDense: true,
            isExpanded: true,
            underline: const SizedBox.shrink(),
            dropdownColor: AppColors.studioRaised,
            style: text.bodySmall?.copyWith(color: AppColors.studioInk),
            items: [
              const DropdownMenuItem<String?>(child: Text('Headphones off')),
              for (final DeskOutput o in desk.outputs)
                DropdownMenuItem<String?>(
                  value: o.id,
                  child: Text(o.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (id) => ref.read(radioDeskControllerProvider.notifier).setMonitor(id),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }
}

/// The master: its meter and fader, the limiter, the shared reverb and echo,
/// and Go live.
class _MasterSection extends ConsumerWidget {
  const _MasterSection({required this.desk});

  final RadioDeskState desk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final controller = ref.read(radioDeskControllerProvider.notifier);
    final DeskMaster master = desk.master;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 64,
          child: Column(
            children: [
              Text(
                'MASTER',
                style: text.labelMedium?.copyWith(
                  color: AppColors.studioInk,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DeskMetersBuilder(
                      builder: (context, m) =>
                          DeskMeter(rmsDb: m.masterRmsDb, peakDb: m.masterPeakDb, label: 'Master level', width: 12),
                    ),
                    Expanded(
                      child: DeskFader(
                        key: const ValueKey('fader-master'),
                        db: master.db,
                        label: 'Master',
                        onChanged: controller.setMaster,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${dbLabel(master.db)} dB',
                style: text.labelSmall?.copyWith(color: AppColors.studioMuted, fontFeatures: deskTabular),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DeskGoLiveButton(),
              const SizedBox(height: AppSpacing.sm),
              DeskMetersBuilder(
                builder: (context, m) => GainReductionMeter(db: m.limiterGrDb, label: 'Limiter'),
              ),
              const SizedBox(height: AppSpacing.sm),
              _EffectSlider(
                label: 'Reverb',
                value: master.reverb,
                min: 0,
                max: 1,
                format: (v) => v < 0.34 ? 'Small room' : (v < 0.67 ? 'Hall' : 'Church'),
                onChanged: (v) => controller.setEffects(double.parse(v.toStringAsFixed(2)), master.echoMs),
              ),
              _EffectSlider(
                label: 'Echo',
                value: master.echoMs.toDouble(),
                min: 50,
                max: 1000,
                format: (v) => '${v.round()} ms',
                onChanged: (v) => controller.setEffects(master.reverb, v.round()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EffectSlider extends StatelessWidget {
  const _EffectSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String Function(double) format;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return SizedBox(
      height: 30,
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(label, style: text.bodySmall?.copyWith(color: AppColors.studioInk)),
          ),
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              semanticFormatterCallback: (v) => '$label ${format(v)}',
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 68,
            child: Text(
              format(value),
              textAlign: TextAlign.right,
              style: text.bodySmall?.copyWith(color: AppColors.studioMuted, fontFeatures: deskTabular),
            ),
          ),
        ],
      ),
    );
  }
}

/// Go live / End broadcast for the radio (through the desk when it runs).
class DeskGoLiveButton extends ConsumerStatefulWidget {
  const DeskGoLiveButton({super.key});

  @override
  ConsumerState<DeskGoLiveButton> createState() => _DeskGoLiveButtonState();
}

class _DeskGoLiveButtonState extends ConsumerState<DeskGoLiveButton> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && ref.read(radioMicControllerProvider).status == RadioMicStatus.live) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  static String _clock(Duration d) {
    final String mm = (d.inMinutes % 60).toString().padLeft(2, '0');
    final String ss = (d.inSeconds % 60).toString().padLeft(2, '0');
    return d.inHours > 0 ? '${d.inHours}:$mm:$ss' : '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final RadioMicState mic = ref.watch(radioMicControllerProvider);
    final bool deskRunning = ref.watch(radioDeskControllerProvider.select((d) => d.engineRunning));
    final mics = ref.read(radioMicControllerProvider.notifier);
    final bool busy = mic.status != RadioMicStatus.off;
    final bool canStart = deskRunning || mic.input != null;
    final String label = switch (mic.status) {
      RadioMicStatus.starting => 'Starting…',
      RadioMicStatus.reconnecting => 'Reconnecting…',
      RadioMicStatus.live => 'End broadcast  ${_clock(DateTime.now().difference(mic.since ?? DateTime.now()))}',
      RadioMicStatus.off => 'Go live',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: busy ? AppColors.tallyProgram : AppColors.railAccent,
              foregroundColor: busy ? AppColors.studioInk : AppColors.studioGround,
              disabledBackgroundColor: AppColors.studioRaised,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w800, fontFeatures: deskTabular),
            ),
            icon: Icon(busy ? Icons.stop_circle_outlined : Icons.mic, size: 24),
            label: Text(label),
            onPressed: busy ? mics.endBroadcast : (canStart ? mics.goLive : null),
          ),
        ),
        if (mic.problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              mic.problem!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: AppColors.studioWarn),
            ),
          ),
      ],
    );
  }
}

/// The desk's engine is starting, or couldn't start: then the microphone can
/// still go on air directly.
class _DeskUnavailable extends ConsumerWidget {
  const _DeskUnavailable({required this.desk});

  final RadioDeskState desk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final RadioMicState mic = ref.watch(radioMicControllerProvider);
    final mics = ref.read(radioMicControllerProvider.notifier);
    if (desk.problem == null) {
      return Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: AppSpacing.sm),
            Text('Starting the sound desk…', style: text.bodyMedium?.copyWith(color: AppColors.studioMuted)),
          ],
        ),
      );
    }
    final bool busy = mic.status != RadioMicStatus.off;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.studioWarn, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(desk.problem!, style: text.bodyMedium?.copyWith(color: AppColors.studioWarn)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'You can still go live with one microphone, without cleaning or effects.',
                style: text.bodySmall?.copyWith(color: AppColors.studioMuted),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: 360,
                child: mic.inputs == null
                    ? Text('Looking for microphones…', style: text.bodyMedium?.copyWith(color: AppColors.studioMuted))
                    : DropdownButtonFormField<String>(
                        initialValue: mic.inputId,
                        isExpanded: true,
                        dropdownColor: AppColors.studioRaised,
                        decoration: const InputDecoration(labelText: 'Microphone'),
                        items: [
                          for (final input in mic.inputs!)
                            DropdownMenuItem(
                              value: input.id,
                              child: Text(input.name, overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: busy ? null : (id) => id == null ? null : mics.selectInput(id),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        const SizedBox(width: 312, child: DeskGoLiveButton()),
      ],
    );
  }
}
