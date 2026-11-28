import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/overline_text.dart';
import '../../domain/entities/service_time.dart';
import '../providers/service_times_provider.dart';
import 'dashboard_async_section.dart';

const List<String> _dayNames = [
  'SUNDAY', 'MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY',
];

String _formatTime(String rawStartTime) {
  final parts = rawStartTime.split(':');
  return '${parts[0].padLeft(2, '0')}:${parts.length > 1 ? parts[1] : '00'}';
}

/// "Weekly services" — a 2-column grid, per design-handoff/DESIGN_SPEC.md
/// §5.1.
class WeeklyServicesGrid extends ConsumerWidget {
  const WeeklyServicesGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(serviceTimesProvider);
    return DashboardAsyncSection<List<ServiceTime>>(
      value: asyncValue,
      onRetry: () => ref.invalidate(serviceTimesProvider),
      builder: (context, serviceTimes) {
        if (serviceTimes.isEmpty) return const SizedBox.shrink();
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final serviceTime in serviceTimes)
              SizedBox(
                width: (MediaQuery.sizeOf(context).width -
                        AppSpacing.lg * 2 -
                        AppSpacing.sm) /
                    2,
                child: _ServiceTile(serviceTime: serviceTime),
              ),
          ],
        );
      },
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.serviceTime});

  final ServiceTime serviceTime;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.cardSmRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          OverlineText(
            '${_dayNames[serviceTime.dayOfWeek]} · ${_formatTime(serviceTime.startTime)}',
          ),
          const SizedBox(height: 6),
          Text(
            serviceTime.label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          if (serviceTime.location?.isNotEmpty == true) ...[
            const SizedBox(height: 6),
            Text(
              serviceTime.location!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
