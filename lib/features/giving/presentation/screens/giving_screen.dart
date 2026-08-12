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
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../domain/entities/recurring_gift.dart';
import '../providers/giving_form_provider.dart';
import '../providers/giving_view_model.dart';
import '../state/giving_form_state.dart';
import '../utils/currency_formatting.dart';
import '../widgets/amount_picker.dart';
import '../widgets/fund_picker.dart';
import '../widgets/giving_frequency_toggle.dart';

class GivingScreen extends ConsumerWidget {
  const GivingScreen({super.key});

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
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

    if (!context.mounted) return;
    final state = ref.read(givingViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      final String message = error is Failure
          ? failureMessage(error)
          : 'Something went wrong. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }

    ref.read(givingFormProvider.notifier).reset();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thank you for your gift!')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GivingFormState form = ref.watch(givingFormProvider);
    final bool isSubmitting = ref.watch(
      givingViewModelProvider.select((state) => state.isLoading),
    );
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: PremiumAppBar(
        title: 'Give',
        actions: [
          IconButton(
            tooltip: 'Giving history',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push(AppRoutes.givingHistory),
          ),
        ],
      ),
      body: SafeArea(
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
                      ? () => _submit(context, ref)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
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
