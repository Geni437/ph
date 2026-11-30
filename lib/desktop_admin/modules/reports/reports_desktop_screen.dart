import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../features/admin_console/domain/entities/admin_user.dart';
import '../../../features/admin_console/presentation/providers/admin_users_provider.dart';
import '../../../features/giving/domain/entities/admin_gift.dart';
import '../../../features/giving/domain/entities/gift.dart';
import '../../../features/giving/presentation/providers/all_gifts_provider.dart';
import '../../../features/giving/presentation/utils/currency_formatting.dart';
import '../dashboard/dashboard_desktop_screen.dart' show monthlyTotalsCents;
import '../dashboard/dashboard_widgets.dart';

/// Trends over a chosen window: totals for the window against the one
/// before it, giving and new members month by month, and where the giving
/// went. Everything is computed from the same lists the Giving and Users
/// pages show, so the numbers always agree.
class ReportsDesktopScreen extends ConsumerStatefulWidget {
  const ReportsDesktopScreen({super.key});

  @override
  ConsumerState<ReportsDesktopScreen> createState() => _ReportsDesktopScreenState();
}

class _ReportsDesktopScreenState extends ConsumerState<ReportsDesktopScreen> {
  int _months = 6;

  @override
  Widget build(BuildContext context) {
    final asyncGifts = ref.watch(allGiftsProvider);
    final asyncUsers = ref.watch(adminUsersProvider);
    final DateTime now = DateTime.now();
    final DateTime start = DateTime(now.year, now.month - (_months - 1));
    final DateTime prevStart = DateTime(start.year, start.month - _months);

    bool inWindow(DateTime d, DateTime from, DateTime to) => !d.isBefore(from) && d.isBefore(to);
    final List<AdminGift>? received = asyncGifts.value?.where((g) => g.status == GiftStatus.succeeded).toList();
    final List<AdminGift>? current = received
        ?.where((g) => inWindow(g.createdAt, start, DateTime(now.year, now.month + 1)))
        .toList();
    final List<AdminGift>? previous = received?.where((g) => inWindow(g.createdAt, prevStart, start)).toList();
    int sum(List<AdminGift> l) => l.fold(0, (a, g) => a + g.amountCents);
    final int? total = current == null ? null : sum(current);
    final int? prevTotal = previous == null ? null : sum(previous);
    final Set<String>? givers = current?.map((g) => g.memberName).toSet();

    final List<AdminUser>? users = asyncUsers.value;
    final int? joined = users?.where((u) => !u.createdAt.isBefore(start)).length;
    final int? prevJoined = users?.where((u) => inWindow(u.createdAt, prevStart, start)).length;

    String? change(int? now, int? before) {
      if (now == null || before == null) return null;
      if (before == 0) return now == 0 ? 'Same as the $_months months before' : 'None in the $_months months before';
      final int pct = ((now - before).abs() * 100 / before).round();
      return '${now >= before ? '+' : '−'}$pct% vs the $_months months before';
    }

    final List<double> memberValues = [
      for (int i = _months - 1; i >= 0; i--)
        () {
          final DateTime m = DateTime(now.year, now.month - i);
          return (users ?? const <AdminUser>[])
              .where((u) => u.createdAt.year == m.year && u.createdAt.month == m.month)
              .length
              .toDouble();
        }(),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Showing ${_months == 12 ? 'the last 12 months' : 'the last $_months months'}, including this one.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 3, label: Text('3 months')),
                  ButtonSegment(value: 6, label: Text('6 months')),
                  ButtonSegment(value: 12, label: Text('12 months')),
                ],
                selected: {_months},
                onSelectionChanged: (s) => setState(() => _months = s.first),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          KpiStrip(
            items: [
              Kpi(
                label: 'Total given',
                value: total == null ? null : formatAmountCents(total),
                error: asyncGifts.hasError,
                comparison: change(total, prevTotal),
              ),
              Kpi(
                label: 'Average per month',
                value: total == null ? null : formatAmountCents(total ~/ _months),
                error: asyncGifts.hasError,
              ),
              Kpi(
                label: 'Gifts',
                value: current?.length.toString(),
                error: asyncGifts.hasError,
                comparison: givers == null ? null : '${givers.length} ${givers.length == 1 ? 'giver' : 'givers'}',
              ),
              Kpi(
                label: 'New members',
                value: joined?.toString(),
                error: asyncUsers.hasError,
                comparison: change(joined, prevJoined),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, c) {
              final Widget giving = BoardCard(
                title: 'Giving by month',
                child: SizedBox(
                  height: 260,
                  child: asyncGifts.when(
                    data: (gifts) => MonthlyBars(values: monthlyTotalsCents(gifts, now, _months), now: now),
                    loading: () => const LoadingRows(),
                    error: (error, stackTrace) => const EmptyNote("Couldn't load giving."),
                  ),
                ),
              );
              final Widget members = BoardCard(
                title: 'New members by month',
                child: SizedBox(
                  height: 260,
                  child: asyncUsers.when(
                    data: (_) => MonthlyBars(values: memberValues, now: now, money: false),
                    loading: () => const LoadingRows(),
                    error: (error, stackTrace) => const EmptyNote("Couldn't load members."),
                  ),
                ),
              );
              if (c.maxWidth < 900) {
                return Column(
                  children: [
                    giving,
                    const SizedBox(height: AppSpacing.lg),
                    members,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: giving),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(flex: 2, child: members),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          BoardCard(
            title: 'Where the giving went',
            trailing: total == null || total == 0
                ? null
                : Text(
                    '${formatAmountCents(total)} in total',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
            child: current == null
                ? (asyncGifts.hasError ? const EmptyNote("Couldn't load giving.") : const LoadingRows())
                : _FundBreakdown(gifts: current),
          ),
        ],
      ),
    );
  }
}

/// One row per fund, largest first, with a share bar.
class _FundBreakdown extends StatelessWidget {
  const _FundBreakdown({required this.gifts});

  final List<AdminGift> gifts;

  @override
  Widget build(BuildContext context) {
    if (gifts.isEmpty) return const EmptyNote('No giving in this period.');
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Map<String, (int, int)> byFund = {};
    for (final g in gifts) {
      final String name = g.fundName ?? 'General giving';
      final (int cents, int count) = byFund[name] ?? (0, 0);
      byFund[name] = (cents + g.amountCents, count + 1);
    }
    final List<MapEntry<String, (int, int)>> rows = byFund.entries.toList()
      ..sort((a, b) => b.value.$1.compareTo(a.value.$1));
    final int total = rows.fold(0, (a, e) => a + e.value.$1);

    return Column(
      children: [
        for (final e in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                SizedBox(
                  width: 220,
                  child: Text(
                    e.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : e.value.$1 / total,
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHigh,
                      color: scheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                SizedBox(
                  width: 56,
                  child: Text(
                    '${total == 0 ? 0 : (e.value.$1 * 100 / total).round()}%',
                    textAlign: TextAlign.right,
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    formatAmountCents(e.value.$1),
                    textAlign: TextAlign.right,
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    '${e.value.$2} ${e.value.$2 == 1 ? 'gift' : 'gifts'}',
                    textAlign: TextAlign.right,
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
