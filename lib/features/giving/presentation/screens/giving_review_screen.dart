import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/env.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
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

/// The last step before payment: a plain-language summary of what's
/// about to be charged, and the actual card entry — Stripe's own
/// secure PaymentSheet, not a custom-built "select a saved card"
/// screen, since collecting real card details outside Stripe's SDK
/// isn't something a custom screen can safely do. On success, this
/// same screen swaps to a thank-you receipt.
class GivingReviewScreen extends ConsumerStatefulWidget {
  const GivingReviewScreen({super.key});

  @override
  ConsumerState<GivingReviewScreen> createState() =>
      _GivingReviewScreenState();
}

class _GivingReviewScreenState extends ConsumerState<GivingReviewScreen> {
  ({String fundName, int amountCents})? _lastGift;

  Future<void> _submit(Fund fund) async {
    final GivingFormState form = ref.read(givingFormProvider);
    if (!form.canSubmit) return;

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
    setState(() => _lastGift = (fundName: fund.name, amountCents: amountCents));
  }

  @override
  Widget build(BuildContext context) {
    final ({String fundName, int amountCents})? lastGift = _lastGift;

    return PremiumScaffold(
      title: 'Review Your Gift',
      body: lastGift == null
          ? _ReviewBody(onSubmit: _submit)
          : _GivingSuccess(
              fundName: lastGift.fundName,
              amountCents: lastGift.amountCents,
              onGiveAgain: () => context.pop(),
            ),
    );
  }
}

class _ReviewBody extends ConsumerWidget {
  const _ReviewBody({required this.onSubmit});

  final void Function(Fund fund) onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GivingFormState form = ref.watch(givingFormProvider);
    final List<Fund> funds = ref.watch(fundsProvider).value ?? const [];
    final Fund? fund = funds.where((f) => f.id == form.fundId).firstOrNull;
    final bool isSubmitting = ref.watch(
      givingViewModelProvider.select((state) => state.isLoading),
    );
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    if (fund == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SafeArea(
      child: MaxWidthCenter(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!Env.isStripeConfigured) const _NotConfiguredBanner(),
                    PremiumCard(
                      child: Column(
                        children: [
                          _SummaryRow(label: 'Cause', value: fund.name),
                          const SizedBox(height: AppSpacing.sm),
                          _SummaryRow(
                            label: 'Amount',
                            value: formatAmountCents(form.amountCents),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _SummaryRow(
                            label: 'Frequency',
                            value: switch (form.frequency) {
                              GivingFrequency.oneTime => 'One-time',
                              GivingFrequency.weekly => 'Weekly',
                              GivingFrequency.monthly => 'Monthly',
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      "You'll enter your card details next, through Stripe's "
                      'secure checkout — your card number never passes '
                      'through this app.',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: PremiumButton(
                label: 'Give ${formatAmountCents(form.amountCents)}',
                isLoading: isSubmitting,
                onPressed: form.canSubmit && Env.isStripeConfigured
                    ? () => onSubmit(fund)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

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
        Text(value, style: Theme.of(context).textTheme.titleSmall),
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

/// A full-screen thank-you receipt instead of a transient snackbar.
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
                    _SummaryRow(label: 'Cause', value: fundName),
                    const SizedBox(height: AppSpacing.sm),
                    _SummaryRow(label: 'Amount', value: amountLabel),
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
