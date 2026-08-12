import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/prayer_focus.dart';
import '../providers/prayer_focus_provider.dart';
import 'dashboard_async_section.dart';

class PrayerFocusCard extends ConsumerWidget {
  const PrayerFocusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(prayerFocusProvider);
    return DashboardAsyncSection<PrayerFocus?>(
      value: asyncValue,
      onRetry: () => ref.invalidate(prayerFocusProvider),
      builder: (context, focus) {
        if (focus == null) return const SizedBox.shrink();
        final TextTheme textTheme = Theme.of(context).textTheme;
        final ColorScheme scheme = Theme.of(context).colorScheme;

        return PremiumCard(
          variant: PremiumCardVariant.gradient,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.volunteer_activism_outlined,
                    size: 18,
                    color: scheme.onPrimary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    "This Week's Prayer Focus",
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                focus.title,
                style: textTheme.titleMedium?.copyWith(color: scheme.onPrimary),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                focus.body,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onPrimary.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
