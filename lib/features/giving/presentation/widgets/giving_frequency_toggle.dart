import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/premium_segmented_control.dart';
import '../providers/giving_form_provider.dart';
import '../state/giving_form_state.dart';

class GivingFrequencyToggle extends ConsumerWidget {
  const GivingFrequencyToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GivingFrequency selected = ref.watch(
      givingFormProvider.select((state) => state.frequency),
    );

    return PremiumSegmentedControl<GivingFrequency>(
      segments: const [
        PremiumSegment(value: GivingFrequency.oneTime, label: 'One-time'),
        PremiumSegment(value: GivingFrequency.weekly, label: 'Weekly'),
        PremiumSegment(value: GivingFrequency.monthly, label: 'Monthly'),
      ],
      selected: selected,
      onChanged: (frequency) =>
          ref.read(givingFormProvider.notifier).setFrequency(frequency),
    );
  }
}
