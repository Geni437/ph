import 'package:flutter/material.dart';

import '../../core/theming/app_spacing.dart';

/// Appears above an `AdminDataTable` once rows are selected — the desktop
/// equivalent of the bulk-action toolbars common in desktop admin panels,
/// with nothing like it in the mobile app (mobile only ever acts on one
/// row at a time).
class AdminBulkActionBar extends StatelessWidget {
  const AdminBulkActionBar({
    required this.selectedCount,
    required this.actions,
    required this.onClearSelection,
    super.key,
  });

  final int selectedCount;
  final List<Widget> actions;
  final VoidCallback onClearSelection;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Clear selection',
              icon: const Icon(Icons.close),
              onPressed: onClearSelection,
            ),
            Text(
              '$selectedCount selected',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const Spacer(),
            for (final action in actions) ...[
              action,
              const SizedBox(width: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}
