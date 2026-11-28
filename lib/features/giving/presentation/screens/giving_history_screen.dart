import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../providers/gift_history_provider.dart';
import '../providers/recurring_gifts_provider.dart';
import '../widgets/gift_history_tile.dart';
import '../widgets/recurring_gift_tile.dart';

/// Past gifts and active recurring gifts as two tabs of one screen —
/// same reasoning `MySermonsScreen` used in Phase 3 for History/Bookmarks.
class GivingHistoryScreen extends StatefulWidget {
  const GivingHistoryScreen({super.key});

  @override
  State<GivingHistoryScreen> createState() => _GivingHistoryScreenState();
}

class _GivingHistoryScreenState extends State<GivingHistoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PremiumScaffold(
      title: 'Giving History',
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Past Gifts'),
              Tab(text: 'Recurring'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [_PastGiftsTab(), _RecurringGiftsTab()],
            ),
          ),
        ],
      ),
    );
  }
}

class _PastGiftsTab extends ConsumerWidget {
  const _PastGiftsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncGifts = ref.watch(giftHistoryProvider);
    return asyncGifts.when(
      data: (gifts) {
        if (gifts.isEmpty) {
          return const _EmptyState(message: "You haven't given yet.");
        }
        return MaxWidthCenter(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: gifts.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => GiftHistoryTile(
              gift: gifts[index],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _EmptyState(
        message: "Couldn't load your giving history.",
        onRetry: () => ref.invalidate(giftHistoryProvider),
      ),
    );
  }
}

class _RecurringGiftsTab extends ConsumerWidget {
  const _RecurringGiftsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRecurringGifts = ref.watch(recurringGiftsProvider);
    return asyncRecurringGifts.when(
      data: (recurringGifts) {
        if (recurringGifts.isEmpty) {
          return const _EmptyState(
            message: "You don't have any recurring gifts yet.",
          );
        }
        return MaxWidthCenter(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: recurringGifts.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => RecurringGiftTile(
              recurringGift: recurringGifts[index],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _EmptyState(
        message: "Couldn't load your recurring gifts.",
        onRetry: () => ref.invalidate(recurringGiftsProvider),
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
