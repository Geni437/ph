import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../domain/entities/fund.dart';
import '../providers/fund_raised_totals_provider.dart';
import '../providers/funds_provider.dart';
import '../utils/currency_formatting.dart';
import '../utils/fund_icon.dart';

/// The causes list: search, a featured campaign, and every active
/// fund with a "Donate" shortcut straight to its detail screen.
class GivingScreen extends ConsumerStatefulWidget {
  const GivingScreen({super.key});

  @override
  ConsumerState<GivingScreen> createState() => _GivingScreenState();
}

class _GivingScreenState extends ConsumerState<GivingScreen> {
  String _query = '';

  void _openFund(Fund fund) =>
      context.push(AppRoutes.givingFund(fund.id), extra: fund);

  @override
  Widget build(BuildContext context) {
    final asyncFunds = ref.watch(fundsProvider);
    final Map<String, int> raisedTotals =
        ref.watch(fundRaisedTotalsProvider).value ?? const {};

    return PremiumScaffold(
      title: 'Giving',
      large: true,
      actions: [
        IconButton(
          tooltip: 'Giving history',
          icon: const Icon(Icons.receipt_long_outlined),
          onPressed: () => context.push(AppRoutes.givingHistory),
        ),
      ],
      body: asyncFunds.when(
        data: (funds) {
          if (funds.isEmpty) {
            return const _EmptyState(message: 'No giving causes yet.');
          }
          final String query = _query.trim().toLowerCase();
          final List<Fund> filtered = query.isEmpty
              ? funds
              : funds
                    .where((fund) => fund.name.toLowerCase().contains(query))
                    .toList();
          final Fund? featured = funds
              .where((fund) => fund.isCampaign)
              .firstOrNull;

          return SafeArea(
            child: MaxWidthCenter(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PremiumTextField(
                      label: 'Search',
                      hint: 'Search causes',
                      prefixIcon: Icons.search,
                      onChanged: (value) => setState(() => _query = value),
                    ),
                    if (featured != null && query.isEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      _FeaturedCauseCard(
                        fund: featured,
                        raisedCents: raisedTotals[featured.id] ?? 0,
                        onTap: () => _openFund(featured),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Select a cause',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xxl,
                        ),
                        child: Center(
                          child: Text(
                            'No causes match "$query".',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      )
                    else
                      for (final fund in filtered)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.sm,
                          ),
                          child: _CauseTile(
                            fund: fund,
                            raisedCents: raisedTotals[fund.id] ?? 0,
                            onTap: () => _openFund(fund),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load giving causes.",
          onRetry: () => ref.invalidate(fundsProvider),
        ),
      ),
    );
  }
}

class _FeaturedCauseCard extends StatelessWidget {
  const _FeaturedCauseCard({
    required this.fund,
    required this.raisedCents,
    required this.onTap,
  });

  final Fund fund;
  final int raisedCents;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int goalCents = fund.goalAmountCents!;
    final int pct = ((raisedCents / goalCents).clamp(0, 1) * 100).round();

    return PremiumCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.secondaryContainer,
            ),
            alignment: Alignment.center,
            child: Icon(
              fundIcon(fund.name),
              size: 20,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: AppRadii.pillRadius,
                  ),
                  child: Text(
                    'Featured',
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(fund.name, style: textTheme.titleSmall),
                Text(
                  '${formatAmountCents(raisedCents)} raised of ${formatAmountCents(goalCents)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$pct%',
            style: textTheme.titleMedium?.copyWith(color: scheme.primary),
          ),
        ],
      ),
    );
  }
}

class _CauseTile extends StatelessWidget {
  const _CauseTile({
    required this.fund,
    required this.raisedCents,
    required this.onTap,
  });

  final Fund fund;
  final int raisedCents;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double? fraction = fund.isCampaign
        ? (raisedCents / fund.goalAmountCents!).clamp(0, 1)
        : null;

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.secondaryContainer,
                ),
                alignment: Alignment.center,
                child: Icon(
                  fundIcon(fund.name),
                  size: 18,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(fund.name, style: textTheme.titleSmall),
                    if (fund.description?.isNotEmpty == true)
                      Text(
                        fund.description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: scheme.outline),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadii.mdRadius,
                  ),
                ),
                child: const Text('Donate'),
              ),
            ],
          ),
          if (fraction != null) ...[
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: AppRadii.pillRadius,
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 4,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
