import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../providers/giving_form_provider.dart';
import '../utils/currency_formatting.dart';

const List<int> _presetAmountsCents = [2500, 5000, 10000, 25000];

class AmountPicker extends ConsumerStatefulWidget {
  const AmountPicker({super.key});

  @override
  ConsumerState<AmountPicker> createState() => _AmountPickerState();
}

class _AmountPickerState extends ConsumerState<AmountPicker> {
  final TextEditingController _customController = TextEditingController();
  bool _isCustom = false;

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _selectPreset(int amountCents) {
    setState(() => _isCustom = false);
    _customController.clear();
    ref.read(givingFormProvider.notifier).setAmountCents(amountCents);
  }

  void _selectCustom() {
    setState(() => _isCustom = true);
    ref.read(givingFormProvider.notifier).setAmountCents(0);
  }

  void _onCustomAmountChanged(String value) {
    final double? dollars = double.tryParse(value);
    final int amountCents = dollars == null ? 0 : (dollars * 100).round();
    ref.read(givingFormProvider.notifier).setAmountCents(amountCents);
  }

  @override
  Widget build(BuildContext context) {
    final int selectedAmountCents = ref.watch(
      givingFormProvider.select((state) => state.amountCents),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final amountCents in _presetAmountsCents)
              ChoiceChip(
                label: Text(formatAmountCents(amountCents)),
                selected: !_isCustom && selectedAmountCents == amountCents,
                onSelected: (_) => _selectPreset(amountCents),
              ),
            ChoiceChip(
              label: const Text('Custom'),
              selected: _isCustom,
              onSelected: (_) => _selectCustom(),
            ),
          ],
        ),
        if (_isCustom) ...[
          const SizedBox(height: AppSpacing.md),
          PremiumTextField(
            label: 'Custom amount',
            hint: '0.00',
            prefixIcon: Icons.attach_money,
            controller: _customController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            onChanged: _onCustomAmountChanged,
          ),
        ],
      ],
    );
  }
}
