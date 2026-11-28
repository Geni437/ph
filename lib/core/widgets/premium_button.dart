import 'package:flutter/material.dart';

import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';

enum PremiumButtonVariant {
  /// Flat accent fill — the primary call-to-action.
  primary,

  /// Solid, theme-colored fill — a secondary action.
  secondary,

  /// Outlined — a tertiary/low-emphasis action.
  tertiary,
}

/// The base CTA button. Every future async action (login, save profile,
/// submit giving) needs a loading state, so it's built in once here rather
/// than re-implemented per feature.
class PremiumButton extends StatefulWidget {
  const PremiumButton({
    required this.label,
    required this.onPressed,
    this.variant = PremiumButtonVariant.primary,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final PremiumButtonVariant variant;
  final bool isLoading;

  bool get _isEnabled => onPressed != null && !isLoading;

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget._isEnabled) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool enabled = widget._isEnabled;

    final Color foreground = switch (widget.variant) {
      PremiumButtonVariant.primary => scheme.onPrimary,
      PremiumButtonVariant.secondary => scheme.onSecondaryContainer,
      PremiumButtonVariant.tertiary => scheme.primary,
    };

    // Heights/radii per design-handoff/DESIGN_SPEC.md §4: primary is
    // 54px/radius16 (gold fill); secondary/tertiary are 48px/radius14
    // (outlined or filled low-emphasis).
    final double height = widget.variant == PremiumButtonVariant.primary
        ? 54
        : 48;
    final BorderRadius radius = widget.variant == PremiumButtonVariant.primary
        ? AppRadii.buttonRadius
        : AppRadii.inputRadius;

    Decoration decoration;
    switch (widget.variant) {
      case PremiumButtonVariant.primary:
        decoration = BoxDecoration(
          color: enabled ? scheme.primary : scheme.surfaceContainerHighest,
          borderRadius: radius,
        );
      case PremiumButtonVariant.secondary:
        decoration = BoxDecoration(
          color: enabled
              ? scheme.secondaryContainer
              : scheme.surfaceContainerHighest,
          borderRadius: radius,
        );
      case PremiumButtonVariant.tertiary:
        decoration = BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: enabled ? scheme.outline : scheme.outlineVariant,
          ),
        );
    }

    final TextStyle? textStyle = widget.variant == PremiumButtonVariant.primary
        ? Theme.of(context).textTheme.labelLarge
        : Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          );

    return GestureDetector(
      onTap: enabled ? widget.onPressed : null,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          decoration: decoration,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isLoading) ...[
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: enabled
                        ? foreground
                        : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  style: textStyle?.copyWith(
                    color: enabled ? foreground : scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
