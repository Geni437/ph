import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/fund.dart';
import '../providers/funds_provider.dart';
import '../providers/giving_form_provider.dart';

/// Same visual pattern as `live_church`'s `CategoryChips`. The first fund
/// is auto-selected once loaded, since Giving always needs one selected —
/// unlike sermon categories, there's no meaningful "none selected" state.
class FundPicker extends ConsumerWidget {
  const FundPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Fund> funds = ref.watch(fundsProvider).value ?? const [];
    final String? selectedFundId = ref.watch(
      givingFormProvider.select((state) => state.fundId),
    );

    if (funds.isEmpty) return const SizedBox.shrink();

    if (selectedFundId == null) {
      unawaited(
        Future.microtask(
          () => ref.read(givingFormProvider.notifier).setFund(funds.first.id),
        ),
      );
    }

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: funds.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final Fund fund = funds[index];
          return ChoiceChip(
            label: Text(fund.name),
            selected: fund.id == selectedFundId,
            onSelected: (_) =>
                ref.read(givingFormProvider.notifier).setFund(fund.id),
          );
        },
      ),
    );
  }
}
