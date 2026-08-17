import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theming/app_elevation.dart';
import '../theming/app_spacing.dart';

bool _canPop(BuildContext context) {
  final GoRouter? router = GoRouter.maybeOf(context);
  return router != null && router.canPop();
}

/// The base top bar. Supports a transparent "glass" frosted mode for
/// screens with content scrolling behind it (e.g. the auth screens' hero
/// background), and a solid mode for standard screens.
///
/// Two sizes: the default compact bar (pushed/detail screens) and
/// [large] (the 5 bottom-nav tab roots) — a taller, bottom-aligned
/// title in the iOS-large-title style, giving the app's primary
/// screens real visual weight instead of the same 64px bar everywhere.
///
/// Renders a back button automatically once there's somewhere to pop
/// back to ([automaticallyImplyLeading], on by default) — pass an
/// explicit [leading] to override.
class PremiumAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PremiumAppBar({
    required this.title,
    this.glass = false,
    this.actions,
    this.leading,
    this.large = false,
    this.automaticallyImplyLeading = true,
    this.elevated = false,
    super.key,
  });

  final String title;
  final bool glass;
  final List<Widget>? actions;
  final Widget? leading;
  final bool large;
  final bool automaticallyImplyLeading;

  /// Whether the body scrolled out from under the bar — when true, a
  /// subtle shadow appears so the bar reads as sitting above the
  /// content rather than painted flat against it. Driven by
  /// `PremiumScaffold`'s scroll listener; screens using `PremiumAppBar`
  /// directly can pass this in manually if they need the effect.
  final bool elevated;

  static const double _compactHeight = 64;
  static const double _largeHeight = 108;

  @override
  Size get preferredSize =>
      Size.fromHeight(large ? _largeHeight : _compactHeight);

  Widget? _resolveLeading(BuildContext context) {
    if (leading != null) return leading;
    if (!automaticallyImplyLeading || !_canPop(context)) return null;
    return IconButton(
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
      onPressed: context.pop,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget? resolvedLeading = _resolveLeading(context);
    final double height = large ? _largeHeight : _compactHeight;

    final Widget content = large
        ? _LargeTitleContent(
            title: title,
            leading: resolvedLeading,
            actions: actions,
          )
        : Row(
            children: [
              ?resolvedLeading,
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (actions != null) ...actions!,
            ],
          );

    final bool dark = scheme.brightness == Brightness.dark;
    final Widget bar = Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: glass
          ? BoxDecoration(
              color: scheme.surface.withValues(alpha: 0.5),
              border: Border(
                bottom: BorderSide(
                  color: scheme.onSurface.withValues(alpha: 0.06),
                ),
              ),
            )
          : BoxDecoration(
              color: scheme.surface,
              boxShadow: elevated ? AppElevation.shadowSm(dark: dark) : null,
            ),
      child: content,
    );

    if (!glass) {
      return SafeArea(bottom: false, child: bar);
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: SafeArea(bottom: false, child: bar),
      ),
    );
  }
}

class _LargeTitleContent extends StatelessWidget {
  const _LargeTitleContent({
    required this.title,
    required this.leading,
    required this.actions,
  });

  final String title;
  final Widget? leading;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final bool hasTopRow = leading != null || actions != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasTopRow)
          SizedBox(
            height: 40,
            child: Row(
              children: [
                ?leading,
                const Spacer(),
                if (actions != null) ...actions!,
              ],
            ),
          ),
        Expanded(
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
