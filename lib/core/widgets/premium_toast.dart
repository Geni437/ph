import 'dart:async';

import 'package:flutter/material.dart';

import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';

/// A gold pill toast, centred 104px from the bottom, auto-dismissing
/// after 1.8s — per design-handoff/DESIGN_SPEC.md §2/§4. Used for
/// share/copy, save, download, "plan added", sleep timer and day
/// complete confirmations; replaces ad-hoc `SnackBar` usage.
void showPremiumToast(BuildContext context, String message) {
  final OverlayState? overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _PremiumToast(
      message: message,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _PremiumToast extends StatefulWidget {
  const _PremiumToast({required this.message, required this.onDone});

  final String message;
  final VoidCallback onDone;

  @override
  State<_PremiumToast> createState() => _PremiumToastState();
}

class _PremiumToastState extends State<_PremiumToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    unawaited(_controller.forward());
    unawaited(Future.delayed(const Duration(milliseconds: 1800), () async {
      if (!mounted) return;
      await _controller.reverse();
      if (mounted) widget.onDone();
    }));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 104,
      child: Center(
        child: FadeTransition(
          opacity: _controller,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut)),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                borderRadius: AppRadii.pillRadius,
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                widget.message,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: scheme.onTertiaryContainer,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
