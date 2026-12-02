import 'package:flutter/material.dart';

import '../theming/app_radii.dart';

/// The ministry's illustrated icon set (assets/icons): gold glyphs, and the
/// same glyphs on their coloured, gold-rimmed tiles.
enum BrandIcon {
  bible,
  church,
  community,
  giving,
  lifeGroups('life_groups'),
  liveTv('live_tv'),
  messages,
  news,
  prayer,
  prayerRequests('prayer_requests'),
  propheticSeed('prophetic_seed'),
  radio,
  spiritFellowship('spirit_fellowship'),
  studyPlan('study_plan'),
  video,

  // Follow the ministry: generic glyphs in the set's style (tool/brand_icons).
  youtube,
  facebook,
  instagram,
  tiktok
  ;

  const BrandIcon([this._file]);

  final String? _file;

  String get _name => _file ?? name;

  /// The finished tile: coloured card, gold rim and glyph.
  String get tile => 'assets/icons/tiles/$_name.webp';

  /// The gold glyph alone, on transparency.
  String get glyph => 'assets/icons/glyphs/$_name.webp';
}

/// A finished icon tile, e.g. beside a row's title.
class BrandTile extends StatelessWidget {
  const BrandTile(this.icon, {this.size = 48, super.key});

  final BrandIcon icon;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    icon.tile,
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}

/// The gold glyph, or a flat silhouette of it in [color] (for tab bars and
/// other places that follow the theme's colours).
class BrandGlyph extends StatelessWidget {
  const BrandGlyph(this.icon, {this.size = 24, this.color, super.key});

  final BrandIcon icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Image.asset(
    icon.glyph,
    width: size,
    height: size,
    color: color,
    colorBlendMode: color == null ? null : BlendMode.srcIn,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}

/// Card backgrounds (assets/backgrounds): text-free illustrations, with room
/// for text on the left.
enum CardBackground {
  awakenRadio('awaken_radio'),
  liveStream('live_stream'),
  propheticSeed('my_prophetic_seed'),
  bible('tile_bible'),
  studyPlan('tile_study_plan'),
  spiritFellowship('spirit_fellowship'),
  community('community_banner'),
  seedPhoto('photo_seed'),
  sundayWorship('event_sunday_worship'),
  bibleStudy('event_midweek_bible_study'),
  propheticService('event_prophetic_deliverance')
  ;

  const CardBackground(this._file);

  final String _file;

  String get asset => 'assets/backgrounds/$_file.webp';

  /// The event card art for a service, from its name: Bible study, prophetic
  /// or deliverance services, and worship for everything else.
  static CardBackground forService(String label) {
    final String name = label.toLowerCase();
    if (name.contains('bible') || name.contains('study') || name.contains('midweek')) return bibleStudy;
    if (name.contains('prophet') || name.contains('deliver') || name.contains('prayer') || name.contains('healing')) {
      return propheticService;
    }
    return sundayWorship;
  }
}

/// A card drawn on one of the [CardBackground]s, clipped to the card radius.
/// [scrim] darkens the left side, where the text sits, so it stays readable
/// over any part of the art.
class BackgroundCard extends StatelessWidget {
  const BackgroundCard({
    required this.background,
    required this.child,
    this.onTap,
    this.alignment = Alignment.centerRight,
    this.scrim,
    this.borderRadius = AppRadii.cardSmRadius,
    super.key,
  });

  final CardBackground background;
  final Widget child;
  final VoidCallback? onTap;
  final Alignment alignment;
  final Color? scrim;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final Color? scrim = this.scrim;
    return Material(
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(background.asset),
            fit: BoxFit.cover,
            alignment: alignment,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: scrim == null
                  ? null
                  : LinearGradient(
                      colors: [
                        scrim,
                        scrim.withValues(alpha: scrim.a * 0.6),
                        scrim.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.5, 0.85],
                    ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
