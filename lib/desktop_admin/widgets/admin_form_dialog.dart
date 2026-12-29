import 'package:flutter/material.dart';

import '../../core/theming/app_spacing.dart';

/// Dialog host for a create/edit form body — replaces the full-screen
/// `*_admin_form_screen.dart` pushes mobile uses, since a dialog is the
/// desktop-appropriate way to present the same form. The form body itself
/// (e.g. `AdminCatalogForm`) is unchanged — it already owns its own field
/// state and calls back on save rather than navigating, so it drops into
/// this host as-is.
Future<void> showAdminFormDialog({
  required BuildContext context,
  required String title,
  required Widget child,
  double width = 480,
}) {
  return showDialog<void>(
    context: context,
    // On the page's own navigator (the menu shell's), not the app's root:
    // forms close with `Navigator.of(pageContext).pop()`, which on the root
    // would pop the page under the dialog and leave a black screen.
    useRootNavigator: false,
    builder: (context) => Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                child,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
