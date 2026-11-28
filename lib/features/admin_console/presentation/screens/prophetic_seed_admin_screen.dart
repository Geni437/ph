import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../prophetic_seed/domain/entities/prophetic_seed_prayer.dart';
import '../providers/admin_prophetic_seed_provider.dart';
import '../widgets/prophetic_seed_campaign_card.dart';
import '../widgets/prophetic_seed_prayer_tile.dart';

/// Admin surface for the "My Prophetic Seed" campaign — the
/// campaign-copy editor (`prophetic_seed_campaign`, a singleton row) plus
/// a read-only list of submitted prayer requests
/// (`prophetic_seed_prayers`). Before this screen existed, the campaign
/// copy was hardcoded in the member app and the ministry had to query
/// the prayers table directly (see migrations 00067/00068's doc
/// comments) — this is that deferred admin UI.
class PropheticSeedAdminScreen extends ConsumerWidget {
  const PropheticSeedAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCampaign = ref.watch(adminPropheticSeedCampaignProvider);
    final asyncPrayers = ref.watch(adminPropheticSeedPrayersProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'Prophetic Seed'),
      body: MaxWidthCenter(
        child: ListView(
          key: const Key('propheticSeedAdminBody'),
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            asyncCampaign.when(
              data: (campaign) => PropheticSeedCampaignCard(campaign: campaign),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) => PremiumCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'My Prophetic Seed Campaign',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text("Couldn't load the campaign."),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () =>
                          ref.invalidate(adminPropheticSeedCampaignProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Prayer Requests',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            asyncPrayers.when(
              data: (prayers) => prayers.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      child: Text('No prayer requests submitted yet.'),
                    )
                  : Column(
                      children: [
                        for (final PropheticSeedPrayer prayer in prayers)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: PropheticSeedPrayerTile(prayer: prayer),
                          ),
                      ],
                    ),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Couldn't load prayer requests."),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(adminPropheticSeedPrayersProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
