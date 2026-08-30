import 'package:flutter/material.dart';

/// Thin `ScaffoldMessenger` wrapper — the desktop equivalent of mobile
/// screens calling `ScaffoldMessenger.of(context).showSnackBar` directly,
/// kept as a named helper so every desktop module shows errors/confirmations
/// the same way.
void showAdminDesktopToast(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
    ),
  );
}
