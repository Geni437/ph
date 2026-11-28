import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/premium_toast.dart';
import '../../../giving/presentation/providers/funds_provider.dart';
import '../../../giving/presentation/providers/giving_form_provider.dart';
import '../../domain/entities/prophetic_seed_campaign.dart';
import '../providers/prophetic_seed_campaign_provider.dart';
import '../providers/prophetic_seed_prayer_controller.dart';
import '../widgets/prayer_request_sheet.dart';
import '../widgets/seed_programme_sheet.dart';

/// "My Prophetic Seed 2026" — the 2026/2027 giving + prayer campaign
/// screen, reached from a banner on Home. A fixed branded/dark campaign
/// treatment regardless of the app's light/dark theme, same reasoning as
/// `HeroCard` elsewhere. No real campaign imagery exists yet
/// (`prophetic-seed-assets.zip` was never provided), so every image slot
/// below uses its documented fallback colour as the actual background for
/// now — swapping in `Image.asset`s later needs no layout changes.
class PropheticSeedScreen extends ConsumerStatefulWidget {
  const PropheticSeedScreen({super.key});

  @override
  ConsumerState<PropheticSeedScreen> createState() => _PropheticSeedScreenState();
}

class _PropheticSeedScreenState extends ConsumerState<PropheticSeedScreen> {
  bool _prayerSent = false;

  Future<void> _giveMySeed() async {
    try {
      final funds = await ref.read(fundsProvider.future);
      final seedFund = funds.where((f) => f.name == 'Prophetic Seed').firstOrNull;
      if (seedFund != null) {
        ref.read(givingFormProvider.notifier).setFund(seedFund.id);
      }
    } on Object {
      // Give still works without a preselected fund -- the member just
      // picks one on the Give screen themselves.
    }
    if (mounted) context.go(AppRoutes.giving);
  }

  Future<void> _openPrayerSheet() async {
    final bool submitted = await showPrayerRequestSheet(context);
    if (submitted && mounted) {
      setState(() => _prayerSent = true);
      ref.read(propheticSeedPrayerControllerProvider.notifier).reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final PropheticSeedCampaign? campaign = ref
        .watch(propheticSeedCampaignProvider)
        .value;

    return PremiumScaffold(
      title: 'My Prophetic Seed 2026',
      actions: [
        IconButton(
          tooltip: 'Share campaign link',
          icon: const Icon(LucideIcons.share2),
          onPressed: () => showPremiumToast(context, 'Campaign link copied'),
        ),
      ],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SeedHero(campaign: campaign),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: _SeedTile(
                      icon: LucideIcons.creditCard,
                      title: 'Give My Seed',
                      subtitle: 'Make your voluntary offering',
                      gold: true,
                      backgroundColor: AppColors.navySurfaceWarm,
                      onTap: _giveMySeed,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SeedTile(
                      icon: LucideIcons.handHeart,
                      title: _prayerSent ? 'Prayer sent ✓' : 'Prayer Request',
                      subtitle: _prayerSent
                          ? 'Tap to add another prayer'
                          : 'Submit your 2027 prayer',
                      backgroundColor: AppColors.navySurfaceRaised,
                      onTap: _openPrayerSheet,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _SeedTile(
                      icon: LucideIcons.play,
                      title: 'The Message',
                      subtitle: 'Watch and read teachings',
                      backgroundColor: AppColors.navySurfaceRaised,
                      onTap: () => context.go(AppRoutes.sermons),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SeedTile(
                      icon: LucideIcons.calendar,
                      title: 'Programme',
                      subtitle: 'Service date, time and details',
                      backgroundColor: AppColors.navySurfaceWarm,
                      onTap: () => showSeedProgrammeSheet(
                        context,
                        serviceDate: campaign?.serviceDate,
                        serviceTime: campaign?.serviceTime,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _ThemeScriptureCard(campaign: campaign),
              const SizedBox(height: AppSpacing.lg),
              PremiumButton(
                label: 'Sow my seed',
                onPressed: _giveMySeed,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeedHero extends StatelessWidget {
  const _SeedHero({required this.campaign});

  final PropheticSeedCampaign? campaign;

  @override
  Widget build(BuildContext context) {
    final String title = campaign?.heroTitle ?? 'My Prophetic Seed 2026';
    final String subtitle =
        campaign?.heroSubtitle ??
        'The seed of faith, the year of new beginnings';

    return Container(
      height: 300,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.navySurfaceRaised,
        borderRadius: AppRadii.heroRadius,
        border: Border.all(color: AppColors.navyBorderRaised),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'AWAKEN CITY CHURCH',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.goldLight,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.fraunces(
              fontSize: 40,
              fontWeight: FontWeight.w600,
              height: 1.02,
              color: AppColors.goldLight,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.darkTextSecondary,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.navyBg.withValues(alpha: 0.7),
              borderRadius: AppRadii.pillRadius,
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '2026',
                  style: GoogleFonts.fraunces(fontSize: 17, color: AppColors.goldLight),
                ),
                const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.goldLight),
                Text(
                  '2027',
                  style: GoogleFonts.fraunces(fontSize: 17, color: AppColors.goldLight),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SeedTile extends StatelessWidget {
  const _SeedTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.onTap,
    this.gold = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color backgroundColor;
  final bool gold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.lgRadius,
      child: Container(
        height: 136,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: AppRadii.lgRadius,
          border: gold
              ? Border.all(color: AppColors.gold.withValues(alpha: 0.55))
              : Border.all(color: AppColors.navyBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: gold ? AppColors.gold : AppColors.gold.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: gold ? AppColors.onGold : AppColors.goldLight,
              ),
            ),
            const Spacer(),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.darkTextSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeScriptureCard extends StatelessWidget {
  const _ThemeScriptureCard({required this.campaign});

  final PropheticSeedCampaign? campaign;

  @override
  Widget build(BuildContext context) {
    final String reference =
        campaign?.themeScriptureReference ?? 'Genesis 8:22 · KJV';
    final String text =
        campaign?.themeScriptureText ??
        'While the earth remaineth, seedtime and harvest, and cold and heat, '
            'and summer and winter, and day and night shall not cease.';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.navySurfaceWarm,
        borderRadius: AppRadii.lgRadius,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THEME SCRIPTURE',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reference,
                      style: GoogleFonts.fraunces(fontSize: 20, color: Colors.white),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => showPremiumToast(context, '$reference ready to share'),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.navyBg.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
                  ),
                  child: const Icon(LucideIcons.share2, size: 18, color: AppColors.goldLight),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '"$text"',
            style: GoogleFonts.fraunces(
              fontSize: 18,
              height: 1.55,
              color: AppColors.darkTextBody,
            ),
          ),
        ],
      ),
    );
  }
}
