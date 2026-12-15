import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theming/app_spacing.dart';

/// A calm centred message (empty, error, gone) with an optional next step;
/// still pull-to-refresh.
class EventsMessage extends StatelessWidget {
  const EventsMessage({required this.text, this.action, this.onAction, super.key});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl, vertical: AppSpacing.giant),
      children: [
        Icon(LucideIcons.calendar, size: 40, color: scheme.primary),
        const SizedBox(height: AppSpacing.md),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        if (action != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Center(child: TextButton(onPressed: onAction, child: Text(action!))),
        ],
      ],
    );
  }
}
