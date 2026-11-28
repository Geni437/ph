import 'package:flutter/material.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../prophetic_seed/domain/entities/prophetic_seed_prayer.dart';
import '../../../prophetic_seed/presentation/providers/prophetic_seed_prayer_controller.dart';

/// One submitted prayer request — admin-only read (see migration 00067's
/// `seed_prayers_select_own_or_admin` policy). `keepPrivate` reflects
/// what the member chose when submitting; it's surfaced here as a label
/// only, every row is already admin-visible regardless.
class PropheticSeedPrayerTile extends StatelessWidget {
  const PropheticSeedPrayerTile({required this.prayer, super.key});

  final PropheticSeedPrayer prayer;

  String get _categoryLabel {
    final PropheticSeedPrayerCategory? category = PropheticSeedPrayerCategory
        .values
        .where((c) => c.name == prayer.category)
        .firstOrNull;
    return category?.label ?? prayer.category;
  }

  String get _formattedDate {
    final DateTime d = prayer.createdAt.toLocal();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _categoryLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (prayer.keepPrivate)
                Icon(
                  Icons.lock_outline,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
              const Spacer(),
              Text(
                _formattedDate,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(prayer.prayerText),
        ],
      ),
    );
  }
}
