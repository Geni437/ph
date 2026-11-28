import 'package:flutter/material.dart';

import '../theming/app_colors.dart';
import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';

/// The Home/Live Service hero — per design-handoff/DESIGN_SPEC.md §4 and
/// the reference prototype's exact SVG: `surfaceRaised`-toned background,
/// radius 22, four concentric thin gold rings behind a centred logo (radii
/// 0.436/0.626/0.838/1.073 × half-width, opacities .45/.25/.14/.08), an
/// optional LIVE badge top-left, an optional location pill top-right, and
/// a gold round play button bottom-right.
class HeroCard extends StatelessWidget {
  const HeroCard({
    required this.logoAsset,
    this.isLive = false,
    this.locationLabel,
    this.onTapPlay,
    this.height = 220,
    this.bordered = true,
    super.key,
  });

  final String logoAsset;
  final bool isLive;
  final String? locationLabel;
  final VoidCallback? onTapPlay;
  final double height;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: bordered ? AppRadii.heroRadius : BorderRadius.zero,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.navySurfaceRaised,
          borderRadius: bordered ? AppRadii.heroRadius : null,
          border: bordered
              ? Border.all(color: AppColors.navyBorderRaised)
              : null,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(child: CustomPaint(painter: _RingsPainter())),
            Image.asset(logoAsset, width: height * 0.59, height: height * 0.59),
            if (isLive)
              const Positioned(
                top: AppSpacing.md,
                left: AppSpacing.md,
                child: _LiveBadge(),
              ),
            if (locationLabel != null)
              Positioned(
                top: AppSpacing.md,
                right: AppSpacing.md,
                child: _Pill(label: locationLabel!),
              ),
            if (onTapPlay != null)
              Positioned(
                bottom: AppSpacing.md,
                right: AppSpacing.md,
                child: _PlayButton(onTap: onTapPlay!),
              ),
          ],
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter();

  static const List<(double radiusFraction, double opacity, double strokeWidth)>
  _rings = [
    (0.436, 0.45, 1.5),
    (0.626, 0.25, 1),
    (0.838, 0.14, 1),
    (1.073, 0.08, 1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double halfWidth = size.width / 2;
    for (final (radiusFraction, opacity, strokeWidth) in _rings) {
      final Paint paint = Paint()
        ..color = AppColors.gold.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, halfWidth * radiusFraction, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
      decoration: const BoxDecoration(
        color: AppColors.live,
        borderRadius: AppRadii.smRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            'LIVE',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.navyBg.withValues(alpha: 0.75),
        borderRadius: AppRadii.pillRadius,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
        child: Icon(Icons.play_arrow_rounded, color: scheme.onPrimary, size: 28),
      ),
    );
  }
}
