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
                child: purchase.status == GivingPurchaseStatus.success ? const _ThankYou() : const _GivingForm(),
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
    final String? fundName = funds.where((f) => f.id == form.fundId).map((f) => f.name).firstOrNull;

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
    final String fundName = funds.where((f) => f.id == form.fundId).map((f) => f.name).firstOrNull ?? 'ministry';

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
    final bool canSubmit =
        form.canSubmit &&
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
            onChanged: (frequency) => ref.read(givingFormProvider.notifier).setFrequency(frequency),
          ),
          const SizedBox(height: AppSpacing.xl),
          const SectionKicker('Pay with'),
          const SizedBox(height: AppSpacing.sm),
          const _PaymentMethodGrid(),
          const SizedBox(height: AppSpacing.xl),
          if (purchase.status == GivingPurchaseStatus.error && purchase.errorMessage != null)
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
            isLoading:
                purchase.status == GivingPurchaseStatus.purchasing || purchase.status == GivingPurchaseStatus.verifying,
            onPressed: canSubmit
                ? () {
                    // No login wall elsewhere in the app, but a gift still
                    // needs an account to attribute the Play Billing
                    // receipt to -- ask for sign-in only at this point of
                    // actual need, not before.
                    final AuthStatus authStatus =
                        ref.read(authStateChangesProvider).value ?? const AuthStatus.unknown();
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

/// The chosen amount, large and unboxed.
class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({required this.form});

  final GivingFormState form;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool empty = form.amountCents == 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        children: [
          Text('Your gift', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            empty ? 'Choose an amount' : formatAmountCents(form.amountCents),
            textAlign: TextAlign.center,
            style: GoogleFonts.fraunces(
              fontSize: empty ? 28 : 56,
              fontWeight: FontWeight.w600,
              height: 1.1,
              color: empty ? scheme.onSurfaceVariant : scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// "$5.00" reads as "$5" on a chip.
String _chipAmount(int cents) {
  final String full = formatAmountCents(cents);
  return cents % 100 == 0 ? full.replaceAll(RegExp(r'[.,]00$'), '') : full;
}

class _PresetGrid extends ConsumerWidget {
  const _PresetGrid({required this.selectedAmountCents});

  final int selectedAmountCents;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<int> amounts = GivingProductCatalog.tierAmountsCents;
    return Row(
      children: [
        for (int i = 0; i < amounts.length; i++) ...[
          if (i != 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _PresetChip(
              label: _chipAmount(amounts[i]),
              selected: selectedAmountCents == amounts[i],
              onTap: () => ref.read(givingFormProvider.notifier).setAmountCents(amounts[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? scheme.primary : scheme.surfaceContainer,
        borderRadius: AppRadii.pillRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.pillRadius,
          child: SizedBox(
            height: 48,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: selected ? scheme.onPrimary : scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The funds as one list with a radio mark, so each description reads in full.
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
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: AppRadii.cardSmRadius,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < funds.length; i++) ...[
            if (i != 0) Divider(height: 1, indent: AppSpacing.lg, color: scheme.outlineVariant),
            _FundTile(
              fund: funds[i],
              selected: funds[i].id == selectedFundId,
              onTap: () => ref.read(givingFormProvider.notifier).setFund(funds[i].id),
            ),
          ],
        ],
      ),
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
    final TextTheme text = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fund.name, style: text.titleSmall?.copyWith(fontSize: 16)),
                    if (fund.description?.isNotEmpty == true) ...[
                      const SizedBox(height: 2),
                      Text(fund.description!, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: selected ? scheme.primary : scheme.outline,
              ),
            ],
          ),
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
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(color: scheme.surfaceContainer, borderRadius: AppRadii.cardSmRadius),
      child: Row(
        children: [
          Icon(LucideIcons.shieldCheck, size: 20, color: scheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Google Play', style: text.titleSmall?.copyWith(fontSize: 16)),
                Text(
                  'Your saved Google Play payment method',
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
