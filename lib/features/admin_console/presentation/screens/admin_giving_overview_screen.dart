import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../giving/domain/entities/admin_gift.dart';
import '../../../giving/domain/entities/admin_recurring_gift.dart';
import '../../../giving/domain/entities/fund.dart';
import '../../../giving/domain/entities/gift.dart';
import '../../../giving/domain/entities/recurring_gift.dart';
import '../../../giving/presentation/providers/all_gifts_provider.dart';
import '../../../giving/presentation/providers/all_recurring_gifts_provider.dart';
import '../../../giving/presentation/providers/fund_raised_totals_provider.dart';
import '../../../giving/presentation/utils/currency_formatting.dart';
import '../../../giving/presentation/utils/date_formatting.dart';
import '../providers/admin_funds_provider.dart';
import '../providers/fund_delete_view_model.dart';

/// `Gifts`/`Recurring` stay read-only — every write to either still
/// happens exclusively server-side via Stripe (Phase 4's original
/// invariant, unchanged); those two tabs only add the admin-read
/// visibility Phase 4 never granted (see
/// `gifts_admin_select`/`recurring_gifts_admin_select`). `Funds` is
/// different — it's a plain admin-managed catalog, with full authoring.
class AdminGivingOverviewScreen extends StatefulWidget {
  const AdminGivingOverviewScreen({super.key});

  @override
  State<AdminGivingOverviewScreen> createState() =>
      _AdminGivingOverviewScreenState();
}

class _AdminGivingOverviewScreenState extends State<AdminGivingOverviewScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 3,
    vsync: this,
  )..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool onFundsTab = _tabController.index == 2;
    return Scaffold(
      appBar: PremiumAppBar(
        title: 'Giving',
        actions: [
          if (onFundsTab)
            IconButton(
              tooltip: 'Add Fund',
              icon: const Icon(Icons.add),
              onPressed: () => context.push(AdminRoutes.fundNew),
            ),
        ],
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Gifts'),
              Tab(text: 'Recurring'),
              Tab(text: 'Funds'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _AllGiftsTab(),
                _AllRecurringGiftsTab(),
                const _FundsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FundsTab extends ConsumerWidget {
  const _FundsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncFunds = ref.watch(adminFundsProvider);
    return asyncFunds.when(
      data: (funds) {
        if (funds.isEmpty) return const _EmptyState(message: 'No funds yet.');
        return MaxWidthCenter(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: funds.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => _FundTile(fund: funds[index]),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _EmptyState(
        message: "Couldn't load funds.",
        onRetry: () => ref.invalidate(adminFundsProvider),
      ),
    );
  }
}

class _FundTile extends ConsumerWidget {
  const _FundTile({required this.fund});

  final Fund fund;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this fund?',
      message:
          'Members will no longer be able to give toward it. Past gifts '
          'are kept. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref.read(fundDeleteViewModelProvider(fund.id).notifier).delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeleting = ref.watch(
      fundDeleteViewModelProvider(fund.id).select((state) => state.isLoading),
    );
    final List<String> tags = [
      if (fund.isCampaign) 'Campaign',
      if (!fund.isActive) 'Inactive',
    ];
    final Map<String, int> raisedTotals =
        ref.watch(fundRaisedTotalsProvider).value ?? const {};
    final int? raisedCents = fund.isCampaign
        ? (raisedTotals[fund.id] ?? 0)
        : null;

    return PremiumCard(
      onTap: () =>
          context.push(AdminRoutes.fundEdit(fund.id), extra: fund),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      fund.name,
                      style: textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (tags.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        tags.join(' · '),
                        style: textTheme.labelSmall?.copyWith(
                          color: fund.isActive
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (isDeleting)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                IconButton(
                  tooltip: 'Delete',
                  icon: Icon(Icons.delete_outline, color: scheme.error),
                  onPressed: () => _confirmDelete(context, ref),
                ),
            ],
          ),
          if (raisedCents != null) ...[
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (raisedCents / fund.goalAmountCents!).clamp(0, 1),
                minHeight: 4,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${formatAmountCents(raisedCents)} of '
              '${formatAmountCents(fund.goalAmountCents!)} raised',
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AllGiftsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncGifts = ref.watch(allGiftsProvider);
    return asyncGifts.when(
      data: (gifts) {
        if (gifts.isEmpty) return const _EmptyState(message: 'No gifts yet.');
        return MaxWidthCenter(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: gifts.length,
            separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => _AdminGiftTile(gift: gifts[index]),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _EmptyState(
        message: "Couldn't load gifts.",
        onRetry: () => ref.invalidate(allGiftsProvider),
      ),
    );
  }
}

class _AllRecurringGiftsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncGifts = ref.watch(allRecurringGiftsProvider);
    return asyncGifts.when(
      data: (gifts) {
        if (gifts.isEmpty) {
          return const _EmptyState(message: 'No recurring gifts yet.');
        }
        return MaxWidthCenter(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: gifts.length,
            separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) =>
                _AdminRecurringGiftTile(gift: gifts[index]),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _EmptyState(
        message: "Couldn't load recurring gifts.",
        onRetry: () => ref.invalidate(allRecurringGiftsProvider),
      ),
    );
  }
}

class _AdminGiftTile extends StatelessWidget {
  const _AdminGiftTile({required this.gift});

  final AdminGift gift;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final (Color statusColor, String statusLabel) = switch (gift.status) {
      GiftStatus.pending => (scheme.onSurfaceVariant, 'Pending'),
      GiftStatus.succeeded => (scheme.primary, 'Succeeded'),
      GiftStatus.failed => (scheme.error, 'Failed'),
      GiftStatus.refunded => (scheme.onSurfaceVariant, 'Refunded'),
    };

    return PremiumCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(gift.memberName, style: textTheme.titleSmall),
                Text(
                  '${gift.fundName ?? 'Gift'} · ${formatGiftDate(gift.createdAt)}',
                  style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatAmountCents(gift.amountCents, currency: gift.currency),
                style: textTheme.titleSmall,
              ),
              Text(statusLabel, style: textTheme.labelSmall?.copyWith(color: statusColor)),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminRecurringGiftTile extends StatelessWidget {
  const _AdminRecurringGiftTile({required this.gift});

  final AdminRecurringGift gift;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isActive = gift.status == RecurringGiftStatus.active;

    return PremiumCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(gift.memberName, style: textTheme.titleSmall),
                Text(
                  '${gift.fundName ?? 'Gift'} · ${gift.interval.label}',
                  style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatAmountCents(gift.amountCents, currency: gift.currency),
                style: textTheme.titleSmall,
              ),
              Text(
                isActive ? 'Active' : gift.status.name,
                style: textTheme.labelSmall?.copyWith(
                  color: isActive ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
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
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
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
