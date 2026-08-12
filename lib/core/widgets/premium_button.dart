import 'package:flutter/material.dart';

import '../theming/app_colors.dart';
import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';

enum PremiumButtonVariant {
  /// Gradient-filled pill — the primary call-to-action.
  primary,

  /// Solid, theme-colored pill — a secondary action.
  secondary,

  /// Outlined pill — a tertiary/low-emphasis action.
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
    final bool dark = scheme.brightness == Brightness.dark;
    final bool enabled = widget._isEnabled;

    final Color foreground = switch (widget.variant) {
      PremiumButtonVariant.primary => scheme.onPrimary,
      PremiumButtonVariant.secondary => scheme.onSecondaryContainer,
      PremiumButtonVariant.tertiary => scheme.primary,
    };

    Decoration decoration;
    Border? border;
    switch (widget.variant) {
      case PremiumButtonVariant.primary:
        decoration = BoxDecoration(
          gradient: enabled
              ? (dark
                    ? AppColors.sanctuaryGradientDark
                    : AppColors.sanctuaryGradient)
              : null,
          color: enabled ? null : scheme.surfaceContainerHighest,
          borderRadius: AppRadii.pillRadius,
        );
      case PremiumButtonVariant.secondary:
        decoration = BoxDecoration(
          color: enabled
              ? scheme.secondaryContainer
              : scheme.surfaceContainerHighest,
          borderRadius: AppRadii.pillRadius,
        );
      case PremiumButtonVariant.tertiary:
        border = Border.all(
          color: enabled ? scheme.outline : scheme.outlineVariant,
        );
        decoration = BoxDecoration(
          borderRadius: AppRadii.pillRadius,
          border: border,
        );
    }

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
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.md,
          ),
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
              Text(
                widget.label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: enabled ? foreground : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
