import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/env.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/recurring_gift.dart';
import '../providers/funds_provider.dart';
import '../providers/giving_form_provider.dart';
import '../providers/giving_view_model.dart';
import '../state/giving_form_state.dart';
import '../utils/currency_formatting.dart';
import '../widgets/amount_picker.dart';
import '../widgets/fund_picker.dart';
import '../widgets/giving_frequency_toggle.dart';

class GivingScreen extends ConsumerStatefulWidget {
  const GivingScreen({super.key});

  @override
  ConsumerState<GivingScreen> createState() => _GivingScreenState();
}

class _GivingScreenState extends ConsumerState<GivingScreen> {
  ({String fundName, int amountCents})? _lastGift;

  Future<void> _submit() async {
    final GivingFormState form = ref.read(givingFormProvider);
    if (!form.canSubmit) return;

    final String fundName =
        ref
            .read(fundsProvider)
            .value
            ?.firstWhere(
              (fund) => fund.id == form.fundId,
              orElse: () => const Fund(id: '', name: 'Fund'),
            )
            .name ??
        'Fund';

    final notifier = ref.read(givingViewModelProvider.notifier);
    if (form.frequency == GivingFrequency.oneTime) {
      await notifier.giveOnce(
        fundId: form.fundId!,
        amountCents: form.amountCents,
        currency: 'usd',
      );
    } else {
      await notifier.giveRecurring(
        fundId: form.fundId!,
        amountCents: form.amountCents,
        currency: 'usd',
        interval: form.frequency == GivingFrequency.weekly
            ? GivingInterval.weekly
            : GivingInterval.monthly,
      );
    }

    if (!mounted) return;
    final state = ref.read(givingViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      final String message = error is Failure
          ? failureMessage(error)
          : 'Something went wrong. Please try again.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    final int amountCents = form.amountCents;
    ref.read(givingFormProvider.notifier).reset();
    setState(() => _lastGift = (fundName: fundName, amountCents: amountCents));
  }

  @override
  Widget build(BuildContext context) {
    final ({String fundName, int amountCents})? lastGift = _lastGift;

    return PremiumScaffold(
      title: 'Give',
      large: true,
      actions: [
        IconButton(
          tooltip: 'Giving history',
          icon: const Icon(Icons.receipt_long_outlined),
          onPressed: () => context.push(AppRoutes.givingHistory),
        ),
      ],
      body: lastGift == null
          ? _GivingForm(onSubmit: _submit)
          : _GivingSuccess(
              fundName: lastGift.fundName,
              amountCents: lastGift.amountCents,
              onGiveAgain: () => setState(() => _lastGift = null),
            ),
    );
  }
}

class _GivingForm extends ConsumerWidget {
  const _GivingForm({required this.onSubmit});

  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GivingFormState form = ref.watch(givingFormProvider);
    final bool isSubmitting = ref.watch(
      givingViewModelProvider.select((state) => state.isLoading),
    );
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: MaxWidthCenter(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!Env.isStripeConfigured) const _NotConfiguredBanner(),
              Text('Fund', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              const FundPicker(),
              const SizedBox(height: AppSpacing.lg),
              Text('Amount', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              const AmountPicker(),
              const SizedBox(height: AppSpacing.lg),
              Text('Frequency', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              const GivingFrequencyToggle(),
              const SizedBox(height: AppSpacing.xxl),
              PremiumButton(
                label: form.amountCents > 0
                    ? 'Give ${formatAmountCents(form.amountCents)}'
                    : 'Give',
                isLoading: isSubmitting,
                onPressed: form.canSubmit && Env.isStripeConfigured
                    ? onSubmit
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A full-screen thank-you receipt instead of a transient snackbar, per
/// the 2026-08-17 design-token handoff — the gift already succeeded by
/// the time this renders, so "Give Again" is a fresh form, not a retry.
class _GivingSuccess extends StatelessWidget {
  const _GivingSuccess({
    required this.fundName,
    required this.amountCents,
    required this.onGiveAgain,
  });

  final String fundName;
  final int amountCents;
  final VoidCallback onGiveAgain;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String amountLabel = formatAmountCents(amountCents);

    return SafeArea(
      child: MaxWidthCenter(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primaryContainer,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.check_rounded,
                  size: 32,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Thank you for giving',
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Your gift of $amountLabel to $fundName was received.',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              PremiumCard(
                child: Column(
                  children: [
                    _ReceiptRow(label: 'Fund', value: fundName),
                    const SizedBox(height: AppSpacing.sm),
                    _ReceiptRow(label: 'Amount', value: amountLabel),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              PremiumButton(label: 'Give Again', onPressed: onGiveAgain),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        Text(value, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _NotConfiguredBanner extends StatelessWidget {
  const _NotConfiguredBanner();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: AppRadii.mdRadius,
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: scheme.onErrorContainer),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Giving is not configured yet.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
