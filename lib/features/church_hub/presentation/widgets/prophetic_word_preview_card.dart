import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/daily_content.dart';
import '../providers/prophetic_word_provider.dart';
import 'dashboard_async_section.dart';

/// Home's "Prophetic Word" section, replacing the Service Times slot —
/// the newest declaration as a preview, with a tap-through into the
/// full `propheticWordProvider` archive. Distinct from
/// `DailyDeclarationCard` (which shows *today's* declaration only, no
/// link-through): this surfaces the archive itself as a discoverable
/// Home section, matching the "preview card + link to full list"
/// pattern `FeaturedSermonCard` already uses.
class PropheticWordPreviewCard extends ConsumerWidget {
  const PropheticWordPreviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(propheticWordProvider);
    return DashboardAsyncSection<List<DailyContent>>(
      value: asyncValue,
      onRetry: () => ref.invalidate(propheticWordProvider),
      builder: (context, entries) {
        if (entries.isEmpty) return const SizedBox.shrink();
        final DailyContent latest = entries.first;
        final TextTheme textTheme = Theme.of(context).textTheme;
        final ColorScheme scheme = Theme.of(context).colorScheme;

        return PremiumCard(
          onTap: () => context.push(AppRoutes.propheticWord),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Prophetic Word',
                      style: textTheme.labelMedium?.copyWith(color: scheme.primary),
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 18, color: scheme.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                latest.body,
                style: textTheme.titleMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              if (latest.reference != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  latest.reference!,
                  style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
