import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_segmented_control.dart';
import '../../../../core/widgets/section_kicker.dart';
import '../../../auth/domain/entities/auth_status.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../domain/entities/fund.dart';
import '../../domain/giving_product_catalog.dart';
import '../providers/funds_provider.dart';
import '../providers/giving_form_provider.dart';
import '../providers/giving_purchase_controller.dart';
import '../providers/giving_purchase_state.dart';
import '../state/giving_form_state.dart';
import '../utils/currency_formatting.dart';
import '../utils/giving_frequency_labels.dart';

/// Give — a single screen matching design-handoff/DESIGN_SPEC.md §5.5:
/// amount display, preset chips, a fund grid ("Give towards"), a frequency
/// segmented control ("How often"), a payment-method statement ("Pay
/// with" — every gift processes through Google Play Billing, the only
/// real payment rail wired up; no picker, since there's nothing to pick
/// between), the CTA, and a thank-you state after a successful gift.
class GivingScreen extends ConsumerWidget {
  const GivingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final GivingPurchaseState purchase = ref.watch(givingPurchaseControllerProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(onHistory: () => context.push(AppRoutes.givingHistory)),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: purchase.status == GivingPurchaseStatus.success
                    ? const _ThankYou()
                    : const _GivingForm(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.onHistory});

  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GivingFormState form = ref.watch(givingFormProvider);
    final List<Fund> funds = ref.watch(fundsProvider).value ?? const [];
    final String? fundName = funds
        .where((f) => f.id == form.fundId)
        .map((f) => f.name)
        .firstOrNull;

    return Row(
      children: [
        const SizedBox(width: 44, height: 44),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (fundName != null)
                Text(
                  fundName.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              Text(
                'Give',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Giving history',
          icon: const Icon(LucideIcons.clock, size: 20),
          onPressed: onHistory,
        ),
      ],
    );
  }
}

class _ThankYou extends ConsumerWidget {
  const _ThankYou();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final GivingFormState form = ref.watch(givingFormProvider);
    final List<Fund> funds = ref.watch(fundsProvider).value ?? const [];
    final String fundName = funds
        .where((f) => f.id == form.fundId)
        .map((f) => f.name)
        .firstOrNull ??
        'ministry';

    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.massive,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: AppRadii.heroRadius,
          border: Border.all(color: scheme.outline),
        ),
        child: Column(
          children: [
            Image.asset(
              'assets/branding/awaken_logo_icon.png',
              width: 110,
              height: 110,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Thank you!',
              style: GoogleFonts.fraunces(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Your ${fundName.toLowerCase()} of ${formatAmountCents(form.amountCents)} '
              'to Awaken City Church has been received. A receipt is on its way.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: PremiumButton(
                    label: 'Give again',
                    variant: PremiumButtonVariant.tertiary,
                    onPressed: () {
                      ref
                        ..read(givingFormProvider.notifier).reset()
                        ..read(givingPurchaseControllerProvider.notifier).reset();
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: PremiumButton(
                    label: 'Back home',
                    onPressed: () {
                      ref
                        ..read(givingFormProvider.notifier).reset()
                        ..read(givingPurchaseControllerProvider.notifier).reset();
                      context.go(AppRoutes.home);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GivingForm extends ConsumerWidget {
  const _GivingForm();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final GivingFormState form = ref.watch(givingFormProvider);
    final GivingPurchaseState purchase = ref.watch(givingPurchaseControllerProvider);
    final asyncFunds = ref.watch(fundsProvider);
    final bool canSubmit = form.canSubmit &&
        purchase.status != GivingPurchaseStatus.purchasing &&
        purchase.status != GivingPurchaseStatus.verifying;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AmountDisplay(form: form),
          const SizedBox(height: AppSpacing.xl),
          _PresetGrid(selectedAmountCents: form.amountCents),
          const SizedBox(height: AppSpacing.xl),
          const SectionKicker('Give towards'),
          const SizedBox(height: AppSpacing.sm),
          asyncFunds.when(
            data: (funds) => _FundGrid(funds: funds, selectedFundId: form.fundId),
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => Text(
              "Couldn't load giving funds.",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const SectionKicker('How often'),
          const SizedBox(height: AppSpacing.sm),
          PremiumSegmentedControl<GivingFrequency>(
            segments: const [
              PremiumSegment(value: GivingFrequency.oneTime, label: 'One-time'),
              PremiumSegment(value: GivingFrequency.weekly, label: 'Weekly'),
              PremiumSegment(value: GivingFrequency.monthly, label: 'Monthly'),
            ],
            selected: form.frequency,
            onChanged: (frequency) =>
                ref.read(givingFormProvider.notifier).setFrequency(frequency),
          ),
          const SizedBox(height: AppSpacing.xl),
          const SectionKicker('Pay with'),
          const SizedBox(height: AppSpacing.sm),
          const _PaymentMethodGrid(),
          const SizedBox(height: AppSpacing.xl),
          if (purchase.status == GivingPurchaseStatus.error &&
              purchase.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                purchase.errorMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.error,
                ),
              ),
            ),
          PremiumButton(
            label: form.frequency == GivingFrequency.oneTime
                ? 'Give ${formatAmountCents(form.amountCents)}'
                : 'Give ${formatAmountCents(form.amountCents)}'
                    '${givingFrequencyCtaSuffix(form.frequency)}',
            isLoading: purchase.status == GivingPurchaseStatus.purchasing ||
                purchase.status == GivingPurchaseStatus.verifying,
            onPressed: canSubmit
                ? () {
                    // No login wall elsewhere in the app, but a gift still
                    // needs an account to attribute the Play Billing
                    // receipt to -- ask for sign-in only at this point of
                    // actual need, not before.
                    final AuthStatus authStatus =
                        ref.read(authStateChangesProvider).value ??
                            const AuthStatus.unknown();
                    if (authStatus is! AuthStatusAuthenticated) {
                      unawaited(context.push(AppRoutes.login));
                      return;
                    }
                    unawaited(
                      ref
                          .read(givingPurchaseControllerProvider.notifier)
                          .buy(
                            fundId: form.fundId!,
                            amountCents: form.amountCents,
                            frequency: form.frequency,
                          ),
                    );
                  }
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.lock, size: 14, color: scheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Secure payment · Receipt sent by email',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({required this.form});

  final GivingFormState form;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.heroRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            'Your gift',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            form.amountCents == 0
                ? '—'
                : formatAmountCents(form.amountCents),
            style: GoogleFonts.fraunces(
              fontSize: 54,
              fontWeight: FontWeight.w600,
              height: 1.05,
              color: scheme.tertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetGrid extends ConsumerWidget {
  const _PresetGrid({required this.selectedAmountCents});

  final int selectedAmountCents;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final amountCents in GivingProductCatalog.tierAmountsCents)
          SizedBox(
            width: (MediaQuery.sizeOf(context).width - AppSpacing.lg * 2 - AppSpacing.sm * 3) / 4,
            child: _PresetChip(
              label: formatAmountCents(amountCents),
              selected: selectedAmountCents == amountCents,
              onTap: () => ref
                  .read(givingFormProvider.notifier)
                  .setAmountCents(amountCents),
            ),
          ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.mdRadius,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainer,
          borderRadius: AppRadii.mdRadius,
          border: selected ? null : Border.all(color: scheme.outlineVariant),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: selected ? scheme.onPrimary : scheme.onSurface,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _FundGrid extends ConsumerWidget {
  const _FundGrid({required this.funds, required this.selectedFundId});

  final List<Fund> funds;
  final String? selectedFundId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (funds.isEmpty) {
      return Text(
        'No giving funds are set up yet.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      );
    }
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final fund in funds)
          SizedBox(
            width: (MediaQuery.sizeOf(context).width - AppSpacing.lg * 2 - AppSpacing.sm) / 2,
            child: _FundTile(
              fund: fund,
              selected: fund.id == selectedFundId,
              onTap: () => ref.read(givingFormProvider.notifier).setFund(fund.id),
            ),
          ),
      ],
    );
  }
}

class _FundTile extends StatelessWidget {
  const _FundTile({required this.fund, required this.selected, required this.onTap});

  final Fund fund;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.inputRadius,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : scheme.surfaceContainer,
          borderRadius: AppRadii.inputRadius,
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              fund.name,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (fund.description?.isNotEmpty == true)
              Text(
                fund.description!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }
}

/// There's no real Card/EFT/eWallet gateway behind this app — every gift
/// processes through Google Play Billing regardless. A tappable picker for
/// methods that don't actually change anything would mislead donors, so
/// this is a plain, non-interactive statement of the real payment rail.
class _PaymentMethodGrid extends StatelessWidget {
  const _PaymentMethodGrid();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: AppRadii.mdRadius,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.shieldCheck, size: 18, color: scheme.onPrimary),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'Google Play',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
