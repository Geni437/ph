import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../domain/giving_product_catalog.dart';
import '../providers/giving_form_provider.dart';
import '../utils/currency_formatting.dart';

/// A fixed set of preset amounts, not free-form entry — every amount
/// here must exist as a matching in-app purchase product (see
/// `GivingProductCatalog`), and an in-app purchase's price is fixed in
/// the store console, unlike Stripe/PayPal's arbitrary typed amount.
class AmountPicker extends ConsumerWidget {
  const AmountPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int selectedAmountCents = ref.watch(
      givingFormProvider.select((state) => state.amountCents),
    );

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final amountCents in GivingProductCatalog.tierAmountsCents)
          ChoiceChip(
            label: Text(formatAmountCents(amountCents)),
            selected: selectedAmountCents == amountCents,
            onSelected: (_) => ref
                .read(givingFormProvider.notifier)
                .setAmountCents(amountCents),
          ),
      ],
    );
  }
}
