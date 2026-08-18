import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/fund.dart';
import '../providers/fund_raised_totals_provider.dart';
import '../providers/giving_form_provider.dart';
import '../state/giving_form_state.dart';
import '../utils/currency_formatting.dart';
import '../utils/fund_icon.dart';
import '../widgets/amount_picker.dart';
import '../widgets/giving_frequency_toggle.dart';

/// A fund's own donate screen: icon, description, campaign progress if
/// it's goal-tracked, amount, and frequency — [fund] arrives via
/// go_router `extra` from the causes list, which already has it in
/// memory. "Continue" moves to the review step; the actual card entry
/// happens in Stripe's own secure payment sheet from there, not a
/// custom screen.
class FundDetailScreen extends ConsumerStatefulWidget {
  const FundDetailScreen({required this.fund, super.key});

  final Fund fund;

  @override
  ConsumerState<FundDetailScreen> createState() => _FundDetailScreenState();
}

class _FundDetailScreenState extends ConsumerState<FundDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String? currentFundId = ref.watch(
      givingFormProvider.select((state) => state.fundId),
    );
    final bool canSubmit = ref.watch(
      givingFormProvider.select((state) => state.canSubmit),
    );

    // Re-asserted on every build (not just once in initState) — popping
    // back here after "Give Again" resets the shared form, and this
    // screen doesn't get a fresh initState when that happens.
    if (currentFundId != widget.fund.id) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(givingFormProvider.notifier).setFund(widget.fund.id),
      );
    }

    return PremiumScaffold(
      title: widget.fund.name,
      body: SafeArea(
        child: MaxWidthCenter(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: scheme.secondaryContainer,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          fundIcon(widget.fund.name),
                          size: 28,
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(widget.fund.name, style: textTheme.titleLarge),
                      if (widget.fund.description?.isNotEmpty == true) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          widget.fund.description!,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (widget.fund.isCampaign) ...[
                        const SizedBox(height: AppSpacing.lg),
                        _CampaignProgress(fund: widget.fund),
                      ],
                      const SizedBox(height: AppSpacing.xl),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Select amount', style: textTheme.titleMedium),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: AmountPicker(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Frequency', style: textTheme.titleMedium),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const GivingFrequencyToggle(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: PremiumButton(
                  label: 'Continue',
                  onPressed: canSubmit
                      ? () => context.push(AppRoutes.givingReview)
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CampaignProgress extends ConsumerWidget {
  const _CampaignProgress({required this.fund});

  final Fund fund;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int goalCents = fund.goalAmountCents!;
    final int raisedCents =
        ref.watch(fundRaisedTotalsProvider).value?[fund.id] ?? 0;
    final double fraction = (raisedCents / goalCents).clamp(0, 1);

    return Column(
      children: [
        Text(
          'GOAL',
          style: textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: 72,
          height: 72,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: fraction,
                strokeWidth: 6,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
              Text(
                '${(fraction * 100).round()}%',
                style: textTheme.titleSmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${formatAmountCents(raisedCents)} of ${formatAmountCents(goalCents)}',
          style: textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
