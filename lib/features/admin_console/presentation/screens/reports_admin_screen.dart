import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../giving/domain/entities/gift.dart';
import '../../../giving/presentation/providers/all_gifts_provider.dart';
import '../providers/admin_announcements_provider.dart';
import '../providers/admin_events_provider.dart';
import '../providers/admin_sermons_provider.dart';
import '../providers/admin_users_provider.dart';

const List<String> _monthAbbrevs = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// The last 6 calendar months including the current one, oldest first.
List<DateTime> _lastSixMonths() {
  final now = DateTime.now();
  return List.generate(6, (i) => DateTime(now.year, now.month - (5 - i)));
}

/// Charts, not just numbers, across giving/users/content — per the
/// client's explicit ask for real analytics. Every chart reuses an
/// admin provider already built for another screen; no new backend
/// queries were added for this one.
class ReportsAdminScreen extends StatelessWidget {
  const ReportsAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PremiumAppBar(title: 'Reports & Analytics'),
      body: MaxWidthCenter(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: const [
            _ChartSection(title: 'Giving — Last 6 Months', child: _GivingChart()),
            SizedBox(height: AppSpacing.lg),
            _ChartSection(
              title: 'New Members — Last 6 Months',
              child: _NewUsersChart(),
            ),
            SizedBox(height: AppSpacing.lg),
            _ChartSection(title: 'Content Published', child: _ContentMixChart()),
          ],
        ),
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
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(height: 200, child: child),
        ],
      ),
    );
  }
}

class _GivingChart extends ConsumerWidget {
  const _GivingChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(allGiftsProvider);
    return async.when(
      data: (gifts) {
        final months = _lastSixMonths();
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
  const _NewUsersChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminUsersProvider);
    return async.when(
      data: (users) {
        final months = _lastSixMonths();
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

/// A minimal, general-purpose bar chart — every chart on this screen is
/// "one bar per label", just with different data behind it, so one
/// widget covers all three instead of three near-identical ones.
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
