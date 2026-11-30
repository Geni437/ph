import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theming/app_colors.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../features/giving/presentation/utils/currency_formatting.dart';
import 'broadcast_status.dart';
import 'dashboard_desktop_screen.dart' show hhmm, monthLabel, niceCeil;

// Building blocks for the desktop dashboard. Colours come from the theme's
// scheme (plus the status colours in AppColors), so dark mode follows.

const double _radius = 12;

bool _isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

Color signalColor(BuildContext context, Signal s) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  final bool dark = _isDark(context);
  return switch (s) {
    Signal.up => dark ? AppColors.statusUpDark : AppColors.statusUpLight,
    Signal.down => scheme.error,
    Signal.checking => dark ? AppColors.statusWaitDark : AppColors.statusWaitLight,
    Signal.off || Signal.unknown => scheme.outline,
  };
}

/// A flat panel with a hairline border: the dashboard's only container.
class BoardCard extends StatelessWidget {
  const BoardCard({required this.child, this.title, this.trailing, this.padding, super.key});

  final Widget child;
  final String? title;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _isDark(context) ? scheme.surfaceContainer : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
        child: title == null
            ? child
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 36,
                    child: Row(
                      children: [
                        Text(
                          title!,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        ?trailing,
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  child,
                ],
              ),
      ),
    );
  }
}

// --- Broadcast chain (the signature: the path a service travels, lit by
// real status) ---------------------------------------------------------------

class ChainNode {
  const ChainNode({required this.label, required this.detail, required this.signal});

  final String label;
  final String detail;
  final Signal signal;
}

class BroadcastChain extends StatelessWidget {
  const BroadcastChain({required this.nodes, super.key});

  final List<ChainNode> nodes;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    // The last two nodes (Facebook, YouTube) branch off the server alongside
    // the members app; drawn as one row with a lighter joint before them.
    return LayoutBuilder(
      builder: (context, c) {
        final double step = c.maxWidth / nodes.length;
        return SizedBox(
          height: 64,
          child: Stack(
            children: [
              for (int i = 0; i < nodes.length - 1; i++)
                Positioned(
                  left: step * i + step / 2,
                  width: step,
                  top: 7,
                  height: 2,
                  child: ColoredBox(
                    color: nodes[i].signal == Signal.up && nodes[i + 1].signal == Signal.up
                        ? signalColor(context, Signal.up)
                        : scheme.outlineVariant,
                  ),
                ),
              for (int i = 0; i < nodes.length; i++)
                Positioned(
                  left: step * i,
                  width: step,
                  top: 0,
                  child: Tooltip(
                    message: '${nodes[i].label}: ${nodes[i].detail}',
                    child: Column(
                      children: [
                        _Dot(signal: nodes[i].signal),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          nodes[i].label,
                          style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          nodes[i].detail,
                          style: text.bodySmall?.copyWith(
                            color: nodes[i].signal == Signal.down ? scheme.error : scheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.signal});

  final Signal signal;

  @override
  Widget build(BuildContext context) {
    final Color c = signalColor(context, signal);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool lit = signal == Signal.up || signal == Signal.down || signal == Signal.checking;
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: lit ? c : scheme.surface,
        border: Border.all(color: c, width: 2),
        boxShadow: lit
            ? [BoxShadow(color: c.withValues(alpha: 0.35), blurRadius: 6, offset: const Offset(0, 1))]
            : null,
      ),
    );
  }
}

class OnAirPill extends StatelessWidget {
  const OnAirPill({required this.onAir, this.since, super.key});

  final bool onAir;
  final DateTime? since;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color red = _isDark(context) ? AppColors.onAirDark : AppColors.onAirLight;
    final String label = onAir ? 'ON AIR${since == null ? '' : ' · since ${hhmm(since!.toLocal())}'}' : 'OFF AIR';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
      decoration: BoxDecoration(
        color: onAir ? red : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: onAir ? red : scheme.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: onAir ? Colors.white : scheme.outline),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: onAir ? Colors.white : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class InfoPair extends StatelessWidget {
  const InfoPair({required this.icon, required this.label, required this.value, super.key});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: scheme.secondary),
        const SizedBox(width: AppSpacing.sm),
        Text('$label  ', style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
        Text(value, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// --- Layout ------------------------------------------------------------------

class TabScroll extends StatelessWidget {
  const TabScroll({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xxl),
      children: children,
    );
  }
}

/// Columns of equal width when there's room, stacked when there isn't.
class ResponsiveColumns extends StatelessWidget {
  const ResponsiveColumns({required this.children, this.minColumnWidth = 340, super.key});

  final List<Widget> children;
  final double minColumnWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final int cols = (c.maxWidth / minColumnWidth).floor().clamp(1, children.length);
        if (cols == 1) {
          return Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.lg),
                children[i],
              ],
            ],
          );
        }
        final List<List<Widget>> rows = [
          for (int i = 0; i < children.length; i += cols) children.sublist(i, (i + cols).clamp(0, children.length)),
        ];
        return Column(
          children: [
            for (int r = 0; r < rows.length; r++) ...[
              if (r > 0) const SizedBox(height: AppSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < cols; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.lg),
                    Expanded(child: i < rows[r].length ? rows[r][i] : const SizedBox.shrink()),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

// --- KPIs ----------------------------------------------------------------------

class Kpi {
  const Kpi({required this.label, required this.value, this.error = false, this.comparison});

  final String label;

  /// Null while loading.
  final String? value;
  final bool error;
  final String? comparison;
}

/// One band divided into cells, not a row of separate cards.
class KpiStrip extends StatelessWidget {
  const KpiStrip({required this.items, super.key});

  final List<Kpi> items;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return BoardCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (int i = 0; i < items.length; i++) ...[
              if (i > 0) VerticalDivider(width: 1, color: scheme.outlineVariant),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(items[i].label, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        items[i].error ? '—' : (items[i].value ?? '…'),
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (items[i].comparison != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          items[i].comparison!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(
                            color: items[i].comparison!.startsWith('+')
                                ? signalColor(context, Signal.up)
                                : items[i].comparison!.startsWith('−')
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// --- Lists ---------------------------------------------------------------------

enum BadgeTone { neutral, live }

class ListRow extends StatelessWidget {
  const ListRow({
    required this.title,
    this.subtitle,
    this.trailing,
    this.badge,
    this.badgeTone = BadgeTone.neutral,
    this.muted = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? trailing;
  final String? badge;
  final BadgeTone badgeTone;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Color badgeColor = badgeTone == BadgeTone.live
        ? (_isDark(context) ? AppColors.onAirDark : AppColors.onAirLight)
        : scheme.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: muted ? scheme.onSurfaceVariant : null,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badge!,
                style: text.labelSmall?.copyWith(color: badgeColor, fontWeight: FontWeight.w700),
              ),
            ),
          ],
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.md),
            Text(
              trailing!,
              style: text.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: muted ? scheme.onSurfaceVariant : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class LoadingRows extends StatelessWidget {
  const LoadingRows({super.key});

  @override
  Widget build(BuildContext context) {
    final Color c = Theme.of(context).colorScheme.surfaceContainerHigh;
    return Column(
      children: [
        for (int i = 0; i < 4; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(6)),
                  ),
                ),
                const SizedBox(width: AppSpacing.xxl),
                Container(
                  width: 48,
                  height: 12,
                  decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(6)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {this.positive = false, super.key});

  final String text;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Icon(
            positive ? Icons.check_circle_outline : Icons.info_outline,
            size: 18,
            color: positive ? signalColor(context, Signal.up) : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}

// --- Needs attention -------------------------------------------------------------

enum Severity { critical, warning, info }

class AttentionItem {
  const AttentionItem({required this.severity, required this.text, this.action});

  final Severity severity;
  final String text;

  /// (button label, route)
  final (String, String)? action;
}

class AttentionRow extends StatelessWidget {
  const AttentionRow({required this.item, super.key});

  final AttentionItem item;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final (IconData icon, Color color) = switch (item.severity) {
      Severity.critical => (Icons.error_outline, scheme.error),
      Severity.warning => (Icons.warning_amber_rounded, signalColor(context, Signal.checking)),
      Severity.info => (Icons.info_outline, scheme.secondary),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(item.text, style: Theme.of(context).textTheme.bodyMedium)),
          if (item.action != null) ...[
            const SizedBox(width: AppSpacing.sm),
            // Same size as the sentence it acts on, centred beside it.
            TextButton(
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                minimumSize: const Size(0, 32),
              ),
              onPressed: () => context.go(item.action!.$2),
              child: Text(item.action!.$1),
            ),
          ],
        ],
      ),
    );
  }
}

// --- Charts ----------------------------------------------------------------------

class WeeklyBars extends StatelessWidget {
  const WeeklyBars({required this.values, required this.now, required this.money, this.height = 220, super.key});

  final List<double> values;
  final DateTime now;
  final bool money;
  final double height;

  @override
  Widget build(BuildContext context) {
    final DateTime monday = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    return _Bars(
      values: values,
      money: money,
      height: height,
      label: (i) {
        final DateTime w = monday.subtract(Duration(days: 7 * (values.length - 1 - i)));
        return i == values.length - 1 ? 'This wk' : '${w.day}/${w.month}';
      },
      labelEvery: 2,
    );
  }
}

class MonthlyBars extends StatelessWidget {
  const MonthlyBars({required this.values, required this.now, this.money = true, this.height = 240, super.key});

  final List<double> values;
  final DateTime now;
  final bool money;
  final double height;

  @override
  Widget build(BuildContext context) {
    return _Bars(
      values: values,
      money: money,
      height: height,
      label: (i) => monthLabel(DateTime(now.year, now.month - (values.length - 1 - i)).month),
      labelEvery: 1,
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars({
    required this.values,
    required this.money,
    required this.height,
    required this.label,
    required this.labelEvery,
  });

  final List<double> values;
  final bool money;

  /// Height of the drawn chart. An all-zero series collapses to a one-line
  /// note instead of holding an empty box this tall.
  final double height;
  final String Function(int) label;
  final int labelEvery;

  String _fmt(double v) {
    if (!money) return v.round().toString();
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(v >= 10000 ? 0 : 1)}k';
    return v.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    if (values.every((v) => v == 0)) {
      return EmptyNote(
        money
            ? 'No giving recorded in this period. Gifts made in the members app appear here.'
            : 'No new members in this period.',
      );
    }
    final double peak = values.reduce((a, b) => a > b ? a : b);
    // Counts step in whole numbers (4 gridlines), so the axis never reads 0, 1, 3, 4.
    final double maxY = money ? niceCeil(peak) : (peak / 4).ceilToDouble().clamp(1, double.infinity) * 4;
    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (_) => FlLine(color: scheme.outlineVariant, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: maxY / 4,
                getTitlesWidget: (v, meta) =>
                    Text(_fmt(v), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (v, meta) {
                  final int i = v.toInt();
                  final bool last = i == values.length - 1;
                  if (!last && (values.length - 1 - i) % labelEvery != 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(label(i), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => scheme.inverseSurface,
              getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                '${label(group.x)}\n${money ? formatAmountCents((rod.toY * 100).round()) : rod.toY.round()}',
                TextStyle(color: scheme.onInverseSurface, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          barGroups: [
            for (int i = 0; i < values.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: values[i],
                    width: 18,
                    color: i == values.length - 1 ? scheme.primary : scheme.primary.withValues(alpha: 0.45),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
