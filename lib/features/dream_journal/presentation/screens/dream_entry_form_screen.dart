import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/dream_entry.dart';
import '../widgets/dream_entry_form.dart';

/// Backs both creating a new entry and editing an existing one — the
/// existing entry (if any) arrives via `extra` from the list screen,
/// which already has it in memory, rather than re-fetching by id.
class DreamEntryFormScreen extends StatelessWidget {
  const DreamEntryFormScreen({this.existingEntry, super.key});

  final DreamEntry? existingEntry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PremiumAppBar(
        title: existingEntry == null ? 'New Dream Entry' : 'Edit Dream Entry',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: DreamEntryForm(
              existingEntry: existingEntry,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
