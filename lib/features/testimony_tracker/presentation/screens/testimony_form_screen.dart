import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/testimony.dart';
import '../widgets/testimony_form.dart';

/// Backs both creating a new testimony and editing an existing one —
/// the existing testimony (if any) arrives via `extra` from the list
/// screen, which already has it in memory, rather than re-fetching by
/// id — the same pattern `DreamEntryFormScreen` established.
class TestimonyFormScreen extends StatelessWidget {
  const TestimonyFormScreen({this.existingTestimony, super.key});

  final Testimony? existingTestimony;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PremiumAppBar(
        title: existingTestimony == null ? 'New Testimony' : 'Edit Testimony',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: TestimonyForm(
              existingTestimony: existingTestimony,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
