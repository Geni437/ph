import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../church_hub/domain/entities/live_tv_program.dart';
import '../widgets/live_tv_program_admin_form.dart';

class LiveTvProgramAdminFormScreen extends StatelessWidget {
  const LiveTvProgramAdminFormScreen({this.existingProgram, super.key});

  final LiveTvProgram? existingProgram;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingProgram != null;
    return Scaffold(
      appBar: PremiumAppBar(
        title: isEditing ? 'Edit Program Slot' : 'New Program Slot',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: LiveTvProgramAdminForm(
              existingProgram: existingProgram,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
