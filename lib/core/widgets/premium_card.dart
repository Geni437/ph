import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theming/app_colors.dart';
import '../theming/app_elevation.dart';
import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';

enum PremiumCardVariant {
  /// Flat surface-colored card — the default, used for most content.
  surface,

  /// Filled with the signature Sanctuary gradient — for hero/CTA surfaces.
  gradient,

  /// Frosted glass over whatever sits behind it — reserved for the app bar
  /// / hero overlay only, per the design system's "use sparingly" rule.
  glass,
}

/// The base rounded, softly-shadowed container every future feature's card
/// (sermon card, event card, giving summary) will build on.
class PremiumCard extends StatelessWidget {
  const PremiumCard({
    required this.child,
    this.variant = PremiumCardVariant.surface,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    super.key,
  });

  final Widget child;
  final PremiumCardVariant variant;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;

    Widget content = Padding(padding: padding, child: child);

    if (variant == PremiumCardVariant.glass) {
      content = ClipRRect(
        borderRadius: AppRadii.lgRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              color: scheme.surface.withValues(alpha: dark ? 0.35 : 0.55),
              borderRadius: AppRadii.lgRadius,
              border: Border.all(
                color: scheme.onSurface.withValues(alpha: 0.08),
              ),
            ),
            child: content,
          ),
        ),
      );
    } else {
      content = Container(
        decoration: BoxDecoration(
          color: variant == PremiumCardVariant.gradient
              ? null
              : scheme.surfaceContainer,
          gradient: variant == PremiumCardVariant.gradient
              ? (dark
                    ? AppColors.sanctuaryGradientDark
                    : AppColors.sanctuaryGradient)
              : null,
          borderRadius: AppRadii.lgRadius,
          // A hairline border + faint blur reads as "nearly flat," per the
          // 2026-08-17 design-token handoff, instead of the app's prior
          // soft drop-shadow look.
          border: variant == PremiumCardVariant.gradient
              ? null
              : Border.all(color: scheme.outlineVariant),
          boxShadow: AppElevation.shadowMd(dark: dark),
        ),
        child: content,
      );
    }

    if (onTap == null) {
      return content;
    }

    return _TappablePremiumCard(onTap: onTap!, child: content);
  }
}

class _TappablePremiumCard extends StatefulWidget {
  const _TappablePremiumCard({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_TappablePremiumCard> createState() => _TappablePremiumCardState();
}

class _TappablePremiumCardState extends State<_TappablePremiumCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: ClipRRect(
        borderRadius: AppRadii.lgRadius,
        child: widget.child
            .animate(target: _pressed ? 1 : 0)
            .scaleXY(begin: 1, end: 0.98),
      ),
    );
  }
}
