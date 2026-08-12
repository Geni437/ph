import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/giving_form_provider.dart';
import '../state/giving_form_state.dart';

class GivingFrequencyToggle extends ConsumerWidget {
  const GivingFrequencyToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GivingFrequency selected = ref.watch(
      givingFormProvider.select((state) => state.frequency),
    );

    return SegmentedButton<GivingFrequency>(
      segments: const [
        ButtonSegment(
          value: GivingFrequency.oneTime,
          label: Text('One-time'),
        ),
        ButtonSegment(value: GivingFrequency.weekly, label: Text('Weekly')),
        ButtonSegment(value: GivingFrequency.monthly, label: Text('Monthly')),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => ref
          .read(givingFormProvider.notifier)
          .setFrequency(selection.first),
    );
  }
}
