import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/service_time.dart';
import '../providers/service_times_provider.dart';
import 'dashboard_async_section.dart';

const List<String> _dayNames = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

String _formatTime(String rawStartTime) {
  final parts = rawStartTime.split(':');
  final hour24 = int.parse(parts[0]);
  final minute = parts[1];
  final period = hour24 < 12 ? 'AM' : 'PM';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  return '$hour12:$minute $period';
}

class ServiceTimesCard extends ConsumerWidget {
  const ServiceTimesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(serviceTimesProvider);
    return DashboardAsyncSection<List<ServiceTime>>(
      value: asyncValue,
      onRetry: () => ref.invalidate(serviceTimesProvider),
      builder: (context, serviceTimes) {
        if (serviceTimes.isEmpty) return const SizedBox.shrink();
        final TextTheme textTheme = Theme.of(context).textTheme;
        final ColorScheme scheme = Theme.of(context).colorScheme;

        return PremiumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Service Times', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              ...serviceTimes.map(
                (serviceTime) => Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${serviceTime.label} · ${_dayNames[serviceTime.dayOfWeek]}',
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        _formatTime(serviceTime.startTime),
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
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
