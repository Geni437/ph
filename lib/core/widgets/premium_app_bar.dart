import 'dart:ui';

import 'package:flutter/material.dart';

import '../theming/app_spacing.dart';

/// The base top bar. Supports a transparent "glass" frosted mode for
/// screens with content scrolling behind it (e.g. the auth screens' hero
/// background), and a solid mode for standard screens.
class PremiumAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PremiumAppBar({
    required this.title,
    this.glass = false,
    this.actions,
    this.leading,
    super.key,
  });

  final String title;
  final bool glass;
  final List<Widget>? actions;
  final Widget? leading;

  static const double _height = 64;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final Widget bar = Container(
      height: _height,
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
          : BoxDecoration(color: scheme.surface),
      child: Row(
        children: [
          ?leading,
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (actions != null) ...actions!,
        ],
      ),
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
