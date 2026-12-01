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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [for (final t in _tiles) _Tile(icon: t.$1, label: t.$2, url: t.$3)],
    );
  }
}

/// A round icon button with its label underneath, opening the platform.
class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, required this.url});

  final IconData icon;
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
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: scheme.surfaceContainer, shape: BoxShape.circle),
                child: Icon(icon, size: 22, color: scheme.onSurface),
              ),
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
