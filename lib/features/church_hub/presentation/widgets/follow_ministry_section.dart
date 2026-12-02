import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/brand_art.dart';

/// "Follow the ministry" — 4 social tiles, per design-handoff/
/// DESIGN_SPEC.md §5.1 and §6 (real ministry URLs).
class FollowMinistrySection extends StatelessWidget {
  const FollowMinistrySection({super.key});

  // Generic glyphs in the ministry's icon-set style (not the platforms'
  // logos, which may not be redrawn); the label names each platform.
  static const List<(BrandIcon, String, String)> _tiles = [
    (
      BrandIcon.youtube,
      'YouTube',
      'https://www.youtube.com/@OfficialProphetlincolnchannel',
    ),
    (
      BrandIcon.facebook,
      'Facebook',
      'https://www.facebook.com/ProphetLincolnMinistries/',
    ),
    (
      BrandIcon.instagram,
      'Instagram',
      'https://www.instagram.com/prophet.lincoln.ministries/',
    ),
    (
      BrandIcon.tiktok,
      'TikTok',
      'https://www.tiktok.com/@prophetlincolnministries',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [for (final t in _tiles) _Tile(icon: t.$1, label: t.$2, url: t.$3)],
    );
  }
}

/// A round icon button with its label underneath, opening the platform.
class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, required this.url});

  final BrandIcon icon;
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Follow on $label',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        borderRadius: AppRadii.cardSmRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
          child: Column(
            children: [
              BrandTile(icon, size: 60),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
