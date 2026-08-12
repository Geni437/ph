import 'package:flutter/material.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';

/// Renders a [Failure] as inline, human-readable text under a submit
/// button. Returns an empty [SizedBox] when there's nothing to show, so
/// call sites can render it unconditionally.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({required this.failure, super.key});

  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    final Failure? failure = this.failure;
    if (failure == null) return const SizedBox.shrink();

    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: scheme.error.withValues(alpha: 0.1),
        borderRadius: AppRadii.mdRadius,
      ),
      child: Text(
        failureMessage(failure),
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: scheme.error),
      ),
    );
  }
}
