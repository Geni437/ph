import 'package:flutter/material.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/brand_art.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/testimony.dart';
import 'reaction_bar.dart';

const List<String> _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// "13 December 2026"
String testimonyDate(DateTime t) => '${t.day} ${_months[t.month - 1]} ${t.year}';

/// A testimony's picture, or the church's community art when it has none
/// (or the picture can't load).
class TestimonyPicture extends StatelessWidget {
  const TestimonyPicture({required this.testimony, super.key});

  final Testimony testimony;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Image.asset(
      CardBackground.community.asset,
      fit: BoxFit.cover,
      alignment: Alignment.centerRight,
    );
    final String? url = testimony.imageUrl?.trim();
    if (url == null || url.isEmpty) return fallback;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHigh),
    );
  }
}

/// One testimony in the feed: picture, title, a two-line excerpt and counts.
class TestimonyCard extends StatelessWidget {
  const TestimonyCard({required this.testimony, required this.onTap, super.key});

  final Testimony testimony;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: testimony.title,
      child: PremiumCard(
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
              child: AspectRatio(aspectRatio: 16 / 9, child: TestimonyPicture(testimony: testimony)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(testimony.title, style: text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    testimony.story,
                    style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      ReactionCounts(testimony: testimony),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          testimonyDate(testimony.createdAt),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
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

/// A testimony in Home's horizontal row: the same 232-wide shape as the
/// service cards, picture on top fading into the cream panel.
class TestimonyHomeCard extends StatelessWidget {
  const TestimonyHomeCard({required this.testimony, required this.onTap, super.key});

  final Testimony testimony;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    const Color ink = AppColors.lightText;
    const Color cream = Color(0xFFF2E9D8);
    return Semantics(
      button: true,
      label: testimony.title,
      excludeSemantics: true,
      child: Material(
        color: cream,
        borderRadius: AppRadii.cardSmRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 232,
            child: Stack(
              children: [
                Positioned(left: 0, right: 0, top: 0, height: 104, child: TestimonyPicture(testimony: testimony)),
                const Positioned(
                  left: 0,
                  right: 0,
                  top: 64,
                  height: 40,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00F2E9D8), cream],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.md,
                  right: AppSpacing.md,
                  bottom: AppSpacing.md,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        testimony.title,
                        style: text.titleSmall?.copyWith(color: ink, fontWeight: FontWeight.w700),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      ReactionCounts(testimony: testimony, color: ink.withValues(alpha: 0.72)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
