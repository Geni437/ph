import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../features/admin_console/presentation/providers/admin_prophetic_seed_provider.dart';
import '../../../features/admin_console/presentation/widgets/prophetic_seed_campaign_card.dart';
import '../../../features/admin_console/presentation/widgets/prophetic_seed_prayer_tile.dart';
import '../../../features/prophetic_seed/domain/entities/prophetic_seed_prayer.dart';

/// Campaign-copy editor on the left (fixed width, same reasoning as
/// `ChurchSettingsDesktopScreen`), submitted prayer requests on the
/// right — both visible at once rather than mobile's scroll-through-both
/// single column.
class PropheticSeedDesktopScreen extends ConsumerWidget {
  const PropheticSeedDesktopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCampaign = ref.watch(adminPropheticSeedCampaignProvider);
    final asyncPrayers = ref.watch(adminPropheticSeedPrayersProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: asyncCampaign.when(
                data: (campaign) =>
                    PropheticSeedCampaignCard(campaign: campaign),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Couldn't load the campaign."),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () => ref.invalidate(
                        adminPropheticSeedCampaignProvider,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prayer Requests',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: asyncPrayers.when(
                    data: (prayers) => prayers.isEmpty
                        ? const Text('No prayer requests submitted yet.')
                        : ListView(
                            children: [
                              for (final PropheticSeedPrayer prayer in prayers)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: PropheticSeedPrayerTile(
                                    prayer: prayer,
                                  ),
                                ),
                            ],
                          ),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text("Couldn't load prayer requests."),
                        const SizedBox(height: AppSpacing.sm),
                        TextButton(
                          onPressed: () => ref.invalidate(
                            adminPropheticSeedPrayersProvider,
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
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
