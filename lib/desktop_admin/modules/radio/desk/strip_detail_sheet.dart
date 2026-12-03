import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../features/radio_desk/data/radio_desk_protocol.dart';
import '../../../../features/radio_desk/presentation/providers/radio_desk_controller.dart';
import 'channel_strip.dart';
import 'desk_meter.dart';

/// Opens a strip's settings: preset, cleaning, gate, EQ, compressor, effect
/// sends. Every change applies at once (the presenter hears it).
Future<void> showStripDetail(BuildContext context, String stripId) => showDialog<void>(
  context: context,
  builder: (context) => StripDetailSheet(stripId: stripId),
);

class StripDetailSheet extends ConsumerWidget {
  const StripDetailSheet({required this.stripId, super.key});

  final String stripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final DeskStrip? strip = ref.watch(radioDeskControllerProvider).strips.where((s) => s.id == stripId).firstOrNull;
    final desk = ref.read(radioDeskControllerProvider.notifier);
    if (strip == null) {
      return const AlertDialog(content: Text('This strip was removed.'));
    }
    final StripSettings s = strip.settings;
    final String name = strip.isCart ? 'Cart' : strip.name;
    void patch(StripSettingsPatch p) => desk.updateStrip(stripId, p);

    return Dialog(
      backgroundColor: AppColors.studioPanel,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$name settings',
                style: text.titleMedium?.copyWith(color: AppColors.studioInk, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.md),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<DeskPreset>(
                        showSelectedIcon: false,
                        emptySelectionAllowed: true,
                        segments: [
                          for (final DeskPreset p in DeskPreset.values.where((p) => p != DeskPreset.custom))
                            ButtonSegment(
                              value: p,
                              label: Text(p == DeskPreset.mixerMainMix ? 'Main mix' : presetLabel(p), maxLines: 1),
                            ),
                        ],
                        selected: {if (s.preset != DeskPreset.custom) s.preset},
                        onSelectionChanged: (choice) {
                          if (choice.isNotEmpty) patch(StripSettingsPatch(preset: choice.first));
                        },
                      ),
                      if (s.preset == DeskPreset.custom)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Custom: changed by hand. Pick a preset to start again from it.',
                            style: text.bodySmall?.copyWith(color: AppColors.studioMuted),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      const _Section('Cleaning'),
                      _SwitchRow(
                        label: 'Noise removal',
                        hint: 'Takes out hum, fans and room noise from speech',
                        value: s.denoise,
                        onChanged: (v) => patch(StripSettingsPatch(denoise: v)),
                      ),
                      _SwitchRow(
                        label: 'Rumble filter',
                        hint: 'Cuts low thumps and handling noise (below 80 Hz)',
                        value: s.highpass,
                        onChanged: (v) => patch(StripSettingsPatch(highpass: v)),
                      ),
                      _SwitchRow(
                        label: 'Noise gate',
                        hint: 'Quiets the mic between words',
                        value: s.gateDb != null,
                        onChanged: (v) =>
                            patch(v ? const StripSettingsPatch(gateDb: -50) : const StripSettingsPatch(gateOff: true)),
                      ),
                      if (s.gateDb != null)
                        _SliderRow(
                          label: 'Gate opens at',
                          value: s.gateDb!,
                          min: -80,
                          max: -20,
                          format: (v) => '${v.round()} dB',
                          onChanged: (v) => patch(StripSettingsPatch(gateDb: v.roundToDouble())),
                        ),
                      const _Section('Tone'),
                      for (final (int i, String band) in const [(0, 'Low'), (1, 'Mid'), (2, 'High'), (3, 'Presence')])
                        _SliderRow(
                          label: band,
                          value: s.eq.length > i ? s.eq[i] : 0,
                          min: -12,
                          max: 12,
                          format: (v) => '${v > 0 ? '+' : ''}${v.toStringAsFixed(1)} dB',
                          onChanged: (v) {
                            final List<double> eq = <double>[...s.eq, 0, 0, 0, 0].take(4).toList();
                            eq[i] = double.parse(v.toStringAsFixed(1));
                            patch(StripSettingsPatch(eq: eq));
                          },
                        ),
                      const _Section('Dynamics'),
                      _SliderRow(
                        label: 'Compressor',
                        value: s.comp,
                        min: 0,
                        max: 1,
                        format: (v) => '${(v * 100).round()}%',
                        onChanged: (v) => patch(StripSettingsPatch(comp: double.parse(v.toStringAsFixed(2)))),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: DeskMetersBuilder(
                          builder: (context, meters) => GainReductionMeter(db: meters.strips[stripId]?.grDb ?? 0),
                        ),
                      ),
                      _SliderRow(
                        label: 'Trim',
                        value: s.gainDb,
                        min: -20,
                        max: 20,
                        format: (v) => '${v > 0 ? '+' : ''}${v.toStringAsFixed(1)} dB',
                        onChanged: (v) => patch(StripSettingsPatch(gainDb: double.parse(v.toStringAsFixed(1)))),
                      ),
                      _SwitchRow(
                        label: 'Dip under voices',
                        hint: 'Drops 12 dB while someone is speaking (music beds)',
                        value: s.duck,
                        onChanged: (v) => patch(StripSettingsPatch(duck: v)),
                      ),
                      const _Section('Effects'),
                      _SliderRow(
                        label: 'Reverb',
                        value: s.reverbSend,
                        min: 0,
                        max: 1,
                        format: (v) => '${(v * 100).round()}%',
                        onChanged: (v) => patch(StripSettingsPatch(reverbSend: double.parse(v.toStringAsFixed(2)))),
                      ),
                      _SliderRow(
                        label: 'Echo',
                        value: s.echoSend,
                        min: 0,
                        max: 1,
                        format: (v) => '${(v * 100).round()}%',
                        onChanged: (v) => patch(StripSettingsPatch(echoSend: double.parse(v.toStringAsFixed(2)))),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  if (!strip.isCart)
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: AppColors.studioMuted),
                      onPressed: () {
                        unawaited(desk.removeStrip(stripId));
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Remove from the desk'),
                    ),
                  const Spacer(),
                  FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md, bottom: 2),
    child: Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: AppColors.studioMuted,
        letterSpacing: 1.4,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.label, required this.hint, required this.value, required this.onChanged});

  final String label;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.bodyMedium?.copyWith(color: AppColors.studioInk)),
              Text(hint, style: text.bodySmall?.copyWith(color: AppColors.studioMuted)),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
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
      height: 36,
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Text(label, style: text.bodyMedium?.copyWith(color: AppColors.studioInk)),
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
            width: 64,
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
