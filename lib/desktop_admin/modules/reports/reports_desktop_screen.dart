import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../features/admin_console/presentation/providers/admin_announcements_provider.dart';
import '../../../features/admin_console/presentation/providers/admin_events_provider.dart';
import '../../../features/admin_console/presentation/providers/admin_sermons_provider.dart';
import '../../../features/admin_console/presentation/providers/admin_users_provider.dart';
import '../../../features/giving/domain/entities/gift.dart';
import '../../../features/giving/presentation/providers/all_gifts_provider.dart';

const List<String> _monthAbbrevs = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// The last [count] calendar months including the current one, oldest
/// first.
List<DateTime> _lastMonths(int count) {
  final now = DateTime.now();
  return List.generate(count, (i) => DateTime(now.year, now.month - (count - 1 - i)));
}

/// Same three charts as mobile's `ReportsAdminScreen`, laid out side by
/// side instead of stacked, plus a real date-range control on the two
/// time-series charts — the enhancement extra width actually enables,
/// since mobile hardcodes a fixed 6-month window.
class ReportsDesktopScreen extends StatefulWidget {
  const ReportsDesktopScreen({super.key});

  @override
  State<ReportsDesktopScreen> createState() => _ReportsDesktopScreenState();
}

class _ReportsDesktopScreenState extends State<ReportsDesktopScreen> {
  int _monthsRange = 6;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Reports & Analytics',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 3, label: Text('3 mo')),
                  ButtonSegment(value: 6, label: Text('6 mo')),
                  ButtonSegment(value: 12, label: Text('12 mo')),
                ],
                selected: {_monthsRange},
                onSelectionChanged: (selection) =>
                    setState(() => _monthsRange = selection.first),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _ChartSection(
                    title: 'Giving — Last $_monthsRange Months',
                    child: _GivingChart(monthsRange: _monthsRange),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: _ChartSection(
                    title: 'New Members — Last $_monthsRange Months',
                    child: _NewUsersChart(monthsRange: _monthsRange),
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                const Expanded(
                  child: _ChartSection(
                    title: 'Content Published',
                    child: _ContentMixChart(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartSection extends StatelessWidget {
  const _ChartSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.lg),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _GivingChart extends ConsumerWidget {
  const _GivingChart({required this.monthsRange});

  final int monthsRange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(allGiftsProvider);
    return async.when(
      data: (gifts) {
        final months = _lastMonths(monthsRange);
        final values = months
            .map(
              (month) => gifts
                  .where(
                    (g) =>
                        g.status == GiftStatus.succeeded &&
                        g.createdAt.year == month.year &&
                        g.createdAt.month == month.month,
                  )
                  .fold<int>(0, (sum, g) => sum + g.amountCents) /
                  100,
            )
            .toList();
        return _SimpleBarChart(
          labels: months.map((m) => _monthAbbrevs[m.month - 1]).toList(),
          values: values,
          valueLabel: (v) => '\$${v.toStringAsFixed(0)}',
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => const _ChartError(),
    );
  }
}

class _NewUsersChart extends ConsumerWidget {
  const _NewUsersChart({required this.monthsRange});

  final int monthsRange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminUsersProvider);
    return async.when(
      data: (users) {
        final months = _lastMonths(monthsRange);
        final values = months
            .map(
              (month) => users
                  .where(
                    (u) =>
                        u.createdAt.year == month.year &&
                        u.createdAt.month == month.month,
                  )
                  .length
                  .toDouble(),
            )
            .toList();
        return _SimpleBarChart(
          labels: months.map((m) => _monthAbbrevs[m.month - 1]).toList(),
          values: values,
          valueLabel: (v) => v.toStringAsFixed(0),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => const _ChartError(),
    );
  }
}

class _ContentMixChart extends ConsumerWidget {
  const _ContentMixChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSermons = ref.watch(adminSermonsProvider);
    final asyncEvents = ref.watch(adminEventsProvider);
    final asyncAnnouncements = ref.watch(adminAnnouncementsProvider);

    if (asyncSermons.isLoading || asyncEvents.isLoading || asyncAnnouncements.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (asyncSermons.hasError || asyncEvents.hasError || asyncAnnouncements.hasError) {
      return const _ChartError();
    }

    final values = [
      (asyncSermons.value?.length ?? 0).toDouble(),
      (asyncEvents.value?.length ?? 0).toDouble(),
      (asyncAnnouncements.value?.length ?? 0).toDouble(),
    ];

    return _SimpleBarChart(
      labels: const ['Sermons', 'Events', 'Announcements'],
      values: values,
      valueLabel: (v) => v.toStringAsFixed(0),
    );
  }
}

class _ChartError extends StatelessWidget {
  const _ChartError();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Text(
        "Couldn't load this chart.",
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
    );
  }
}

class _SimpleBarChart extends StatelessWidget {
  const _SimpleBarChart({
    required this.labels,
    required this.values,
    required this.valueLabel,
  });

  final List<String> labels;
  final List<double> values;
  final String Function(double value) valueLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double maxValue = values.fold(0, (max, v) => v > max ? v : max);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxValue == 0 ? 1 : maxValue * 1.2,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                BarTooltipItem(valueLabel(rod.toY), const TextStyle(color: Colors.white)),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final int index = value.toInt();
                if (index < 0 || index >= labels.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    labels[index],
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: [
          for (var i = 0; i < values.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: values[i],
                  color: scheme.primary,
                  width: 18,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
