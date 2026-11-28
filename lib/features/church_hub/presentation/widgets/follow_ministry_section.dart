import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';

/// "Follow the ministry" — 4 social tiles, per design-handoff/
/// DESIGN_SPEC.md §5.1 and §6 (real ministry URLs).
class FollowMinistrySection extends StatelessWidget {
  const FollowMinistrySection({super.key});

  // lucide_icons_flutter has no brand/logo icons (by design) — these are
  // the closest generic stand-ins for each platform.
  static const List<(IconData, String, String)> _tiles = [
    (
      LucideIcons.tv,
      'YouTube',
      'https://www.youtube.com/@OfficialProphetlincolnchannel',
    ),
    (
      LucideIcons.thumbsUp,
      'Facebook',
      'https://www.facebook.com/ProphetLincolnMinistries/',
    ),
    (
      LucideIcons.camera,
      'Instagram',
      'https://www.instagram.com/prophet.lincoln.ministries/',
    ),
    (
      LucideIcons.music,
      'TikTok',
      'https://www.tiktok.com/@prophetlincolnministries',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < _tiles.length; i++) ...[
          if (i != 0) const SizedBox(width: AppSpacing.sm),
          Expanded(child: _Tile(icon: _tiles[i].$1, label: _tiles[i].$2, url: _tiles[i].$3)),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, required this.url});

  final IconData icon;
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      borderRadius: AppRadii.cardSmRadius,
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: AppRadii.cardSmRadius,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: scheme.onSurface),
            const SizedBox(height: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
