import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../features/radio_desk/data/radio_desk_protocol.dart';
import '../../../../features/radio_desk/presentation/providers/radio_desk_controller.dart';
import 'channel_strip.dart';

Future<void> showAddInputDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (context) => const AddInputDialog());

/// Picks a Windows input for the desk. A sound mixer may send its main mix
/// (one stereo strip) or each mic on its own channel (one strip per channel).
class AddInputDialog extends ConsumerStatefulWidget {
  const AddInputDialog({super.key});

  @override
  ConsumerState<AddInputDialog> createState() => _AddInputDialogState();
}

class _AddInputDialogState extends ConsumerState<AddInputDialog> {
  String? _deviceId;
  bool _separate = false;
  final Set<int> _channels = {};
  DeskPreset? _preset;
  bool _adding = false;

  DeskPreset _defaultPreset(DeskInput input) {
    if (_separate) return DeskPreset.studioMic;
    if (input.channels > 2) return DeskPreset.mixerMainMix;
    if (RegExp('microphone array|realtek|webcam|laptop', caseSensitive: false).hasMatch(input.name)) {
      return DeskPreset.laptopMic;
    }
    return DeskPreset.studioMic;
  }

  Future<void> _add(DeskInput input) async {
    setState(() => _adding = true);
    final desk = ref.read(radioDeskControllerProvider.notifier);
    final DeskPreset preset = _preset ?? _defaultPreset(input);
    if (_separate) {
      for (final int c in _channels.toList()..sort()) {
        await desk.addInput(input, ChannelPickChoice.mono(c), preset);
      }
    } else {
      await desk.addInput(input, const ChannelPickChoice.stereo(), preset);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final List<DeskInput> all = ref.watch(radioDeskControllerProvider).inputs;
    final List<DeskInput> inputs = [...all.where((i) => !i.isVirtual), ...all.where((i) => i.isVirtual)];
    final DeskInput? input = inputs.where((i) => i.id == _deviceId).firstOrNull;
    final bool canAdd = input != null && !_adding && (!_separate || _channels.isNotEmpty);

    return AlertDialog(
      backgroundColor: AppColors.studioPanel,
      title: Row(
        children: [
          const Expanded(child: Text('Add an input')),
          IconButton(
            tooltip: 'Look for inputs again',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(radioDeskControllerProvider.notifier).refreshDevices(),
          ),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (inputs.isEmpty)
                Text(
                  'No sound inputs found. Plug in the mixer or microphone, then look again.',
                  style: text.bodyMedium?.copyWith(color: AppColors.studioMuted),
                ),
              for (final DeskInput i in inputs)
                ListTile(
                  dense: true,
                  selected: i.id == _deviceId,
                  selectedTileColor: AppColors.studioRaised,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  leading: Icon(
                    i.isVirtual ? Icons.cable : (i.channels > 2 ? Icons.tune : Icons.mic_none),
                    color: i.isVirtual ? AppColors.studioMuted : AppColors.studioInk,
                  ),
                  title: Text(
                    i.name,
                    style: TextStyle(color: i.isVirtual ? AppColors.studioMuted : AppColors.studioInk),
                  ),
                  subtitle: Text(
                    i.isVirtual ? 'Virtual: usually silent' : '${i.channels} channel${i.channels == 1 ? '' : 's'}',
                    style: text.bodySmall?.copyWith(color: AppColors.studioMuted),
                  ),
                  onTap: () => setState(() {
                    _deviceId = i.id;
                    _separate = false;
                    _channels.clear();
                    _preset = null;
                  }),
                ),
              if (input != null && input.channels >= 2) ...[
                const SizedBox(height: AppSpacing.md),
                Text('What does it carry?', style: text.titleSmall?.copyWith(color: AppColors.studioInk)),
                RadioGroup<bool>(
                  groupValue: _separate,
                  onChanged: (v) => setState(() {
                    _separate = v ?? false;
                    _preset = null;
                  }),
                  child: const Column(
                    children: [
                      RadioListTile<bool>(
                        dense: true,
                        value: false,
                        title: Text('Main mix (stereo)'),
                        subtitle: Text('The mixer’s own mix on one strip'),
                      ),
                      RadioListTile<bool>(
                        dense: true,
                        value: true,
                        title: Text('Each channel separately'),
                        subtitle: Text('One strip per microphone'),
                      ),
                    ],
                  ),
                ),
                if (_separate)
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      for (int c = 0; c < input.channels; c++)
                        FilterChip(
                          label: Text('Channel ${c + 1}'),
                          selected: _channels.contains(c),
                          onSelected: (on) => setState(() => on ? _channels.add(c) : _channels.remove(c)),
                        ),
                    ],
                  ),
              ],
              if (input != null) ...[
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<DeskPreset>(
                  initialValue: _preset ?? _defaultPreset(input),
                  dropdownColor: AppColors.studioRaised,
                  decoration: const InputDecoration(labelText: 'Starting sound'),
                  items: [
                    for (final DeskPreset p in DeskPreset.values.where((p) => p != DeskPreset.custom))
                      DropdownMenuItem(value: p, child: Text(presetLabel(p))),
                  ],
                  onChanged: (p) => setState(() => _preset = p),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: canAdd ? () => _add(input) : null, child: const Text('Add')),
      ],
    );
  }
}
