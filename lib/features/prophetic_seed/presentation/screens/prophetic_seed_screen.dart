import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/brand_art.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_toast.dart';
import '../../../giving/presentation/providers/funds_provider.dart';
import '../../../giving/presentation/providers/giving_form_provider.dart';
import '../../domain/entities/prophetic_seed_campaign.dart';
import '../providers/prophetic_seed_campaign_provider.dart';
import '../providers/prophetic_seed_prayer_controller.dart';
import '../widgets/prayer_request_sheet.dart';

const String _reminderPrefsKey = 'prophetic_seed_reminder_set';

/// How far the page overlaps the cover, and its corner radius.
const double _sheetLip = 28;

/// "My Prophetic Seed": the year-end giving and prayer campaign, reached from
/// Home. A full-bleed hero that folds into the app bar, then one clear
/// action (sow), a second (pray), the service details and the theme
/// scripture. Campaign text comes from the admin-edited
/// `prophetic_seed_campaign` row.
class PropheticSeedScreen extends ConsumerStatefulWidget {
  const PropheticSeedScreen({super.key});

  @override
  ConsumerState<PropheticSeedScreen> createState() => _PropheticSeedScreenState();
}

class _PropheticSeedScreenState extends ConsumerState<PropheticSeedScreen> {
  final ScrollController _scroll = ScrollController();
  bool _collapsed = false;
  bool _prayerSent = false;
  bool? _reminder;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    unawaited(_loadReminder());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double _heroHeight(BuildContext context) => (MediaQuery.sizeOf(context).height * 0.5).clamp(340.0, 480.0);

  void _onScroll() {
    final bool collapsed =
        _scroll.offset > _heroHeight(context) - kToolbarHeight - MediaQuery.paddingOf(context).top - 24;
    if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
  }

  Future<void> _loadReminder() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _reminder = prefs.getBool(_reminderPrefsKey) ?? false);
  }

  Future<void> _setReminder(bool on) async {
    setState(() => _reminder = on);
    await (await SharedPreferences.getInstance()).setBool(_reminderPrefsKey, on);
    if (mounted) showPremiumToast(context, on ? 'We’ll remind you before the service' : 'Reminder off');
  }

  Future<void> _sow() async {
    try {
      final funds = await ref.read(fundsProvider.future);
      final seedFund = funds.where((f) => f.name == 'Prophetic Seed').firstOrNull;
      if (seedFund != null) ref.read(givingFormProvider.notifier).setFund(seedFund.id);
    } on Object {
      // Give still works without a preselected fund: the member picks one.
    }
    if (mounted) context.go(AppRoutes.giving);
  }

  Future<void> _pray() async {
    final bool submitted = await showPrayerRequestSheet(context);
    if (submitted && mounted) {
      setState(() => _prayerSent = true);
      ref.read(propheticSeedPrayerControllerProvider.notifier).reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final PropheticSeedCampaign? campaign = ref.watch(propheticSeedCampaignProvider).value;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final String title = campaign?.heroTitle ?? 'My Prophetic Seed 2026';

    return Scaffold(
      backgroundColor: scheme.surface,
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: _heroHeight(context),
            // Page colour while the cover shows, so no olive edge peeks out
            // under its rounded lip; olive once it has folded away.
            backgroundColor: _collapsed ? (dark ? AppColors.gold : AppColors.goldOnLight) : scheme.surface,
            foregroundColor: AppColors.darkText,
            surfaceTintColor: Colors.transparent,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            title: AnimatedOpacity(
              opacity: _collapsed ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: Text(
                title,
                style: GoogleFonts.fraunces(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.darkText),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _Hero(campaign: campaign, title: title, dark: dark),
            ),
          ),
          SliverToBoxAdapter(
            child: MaxWidthCenter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xs,
                  AppSpacing.xl,
                  AppSpacing.huge + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Actions(prayerSent: _prayerSent, onSow: _sow, onPray: _pray),
                    const SizedBox(height: AppSpacing.huge),
                    const _SectionLabel('The service'),
                    const SizedBox(height: AppSpacing.md),
                    _ServiceCard(campaign: campaign, reminder: _reminder, onReminder: _setReminder),
                    const SizedBox(height: AppSpacing.huge),
                    const _SectionLabel('Theme scripture'),
                    const SizedBox(height: AppSpacing.lg),
                    _Scripture(campaign: campaign),
                    const SizedBox(height: AppSpacing.huge),
                    const _SectionLabel('Go deeper'),
                    const SizedBox(height: AppSpacing.md),
                    _LinkRow(
                      icon: LucideIcons.play,
                      title: 'The message',
                      subtitle: 'Watch and read the teachings',
                      onTap: () => context.go(AppRoutes.sermons),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The campaign cover: olive-to-teal, the logo as a quiet watermark, and the
/// title set large at the bottom-left. Its lower edge is the page's rounded
/// top, so the content reads as a sheet laid over the cover.
class _Hero extends StatelessWidget {
  const _Hero({required this.campaign, required this.title, required this.dark});

  final PropheticSeedCampaign? campaign;
  final String title;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String subtitle = campaign?.heroSubtitle ?? 'The seed of faith, the year of new beginnings';
    return DecoratedBox(
      decoration: BoxDecoration(gradient: dark ? AppColors.sanctuaryGradientDark : AppColors.sanctuaryGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // The seedling in the morning light, darkened towards the bottom
          // where the title sits.
          Image.asset(
            CardBackground.seedPhoto.asset,
            fit: BoxFit.cover,
            alignment: const Alignment(0.3, 0),
            excludeFromSemantics: true,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0A2413).withValues(alpha: 0.15),
                  const Color(0xFF0A2413).withValues(alpha: 0.55),
                  const Color(0xFF0A2413).withValues(alpha: dark ? 0.96 : 0.9),
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, _sheetLip + AppSpacing.xxl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BrandGlyph(BrandIcon.propheticSeed, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        'Awaken City Church · 2026 into 2027',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge?.copyWith(color: AppColors.goldLight, letterSpacing: 0.2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  title,
                  style: GoogleFonts.fraunces(
                    fontSize: 40,
                    fontWeight: FontWeight.w600,
                    height: 1.05,
                    letterSpacing: -0.5,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  subtitle,
                  style: text.bodyLarge?.copyWith(color: AppColors.darkText.withValues(alpha: 0.86), height: 1.4),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: _sheetLip,
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(_sheetLip)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.prayerSent, required this.onSow, required this.onPray});

  final bool prayerSent;
  final VoidCallback onSow;
  final VoidCallback onPray;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    const Size size = Size.fromHeight(54);
    const RoundedRectangleBorder shape = RoundedRectangleBorder(borderRadius: AppRadii.buttonRadius);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: onSow,
          style: FilledButton.styleFrom(minimumSize: size, shape: shape, textStyle: text.titleSmall),
          icon: const Icon(LucideIcons.sprout, size: 20),
          label: const Text('Sow my seed'),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: onPray,
          style: OutlinedButton.styleFrom(
            minimumSize: size,
            shape: shape,
            textStyle: text.titleSmall,
            side: BorderSide(color: scheme.outlineVariant),
          ),
          icon: const Icon(LucideIcons.handHeart, size: 20),
          label: Text(prayerSent ? 'Send another prayer' : 'Send a prayer request'),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: prayerSent
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.circleCheck, size: 16, color: scheme.primary),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          'Your prayer was received. We’re standing with you.',
                          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.campaign, required this.reminder, required this.onReminder});

  final PropheticSeedCampaign? campaign;
  final bool? reminder;
  final ValueChanged<bool> onReminder;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget divider = Divider(height: 1, indent: 56, color: scheme.outlineVariant.withValues(alpha: 0.6));
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: AppRadii.cardRadius,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _DetailRow(
            icon: LucideIcons.calendar,
            label: 'Date',
            value: campaign?.serviceDate ?? AppConfig.propheticSeedServiceDate,
          ),
          divider,
          _DetailRow(
            icon: LucideIcons.clock,
            label: 'Time',
            value: campaign?.serviceTime ?? AppConfig.propheticSeedServiceTime,
          ),
          divider,
          const _DetailRow(icon: LucideIcons.mapPin, label: 'Venue', value: 'Windhoek North'),
          divider,
          const _DetailRow(icon: LucideIcons.tv, label: 'Online', value: 'YouTube & Facebook'),
          divider,
          SwitchListTile(
            value: reminder ?? false,
            onChanged: reminder == null ? null : onReminder,
            contentPadding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
            secondary: Icon(LucideIcons.bell, size: 20, color: scheme.primary),
            title: Text('Remind me', style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: AppSpacing.lg),
              Text(label, style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The year's verse as a pull-quote: serif, a rule on the left, the
/// reference underneath with a copy action.
class _Scripture extends StatelessWidget {
  const _Scripture({required this.campaign});

  final PropheticSeedCampaign? campaign;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String reference = campaign?.themeScriptureReference ?? 'Genesis 8:22 · KJV';
    final String verse =
        campaign?.themeScriptureText ??
        'While the earth remaineth, seedtime and harvest, and cold and heat, '
            'and summer and winter, and day and night shall not cease.';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 3,
            decoration: BoxDecoration(color: scheme.primary, borderRadius: AppRadii.pillRadius),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  verse,
                  style: GoogleFonts.fraunces(fontSize: 21, height: 1.55, color: scheme.onSurface),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        reference,
                        style: text.labelLarge?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Copy verse',
                      icon: Icon(LucideIcons.copy, size: 18, color: scheme.onSurfaceVariant),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: '$verse\n$reference'));
                        if (context.mounted) showPremiumToast(context, 'Verse copied');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: AppRadii.cardRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: AppRadii.thumbRadius),
                child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleSmall),
                    const SizedBox(height: 2),
                    Text(subtitle, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 20, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
