import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../ministries/domain/entities/ministry.dart';
import '../widgets/ministry_admin_form.dart';

class MinistryAdminFormScreen extends StatelessWidget {
  const MinistryAdminFormScreen({this.existingMinistry, super.key});

  final Ministry? existingMinistry;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingMinistry != null;
    return Scaffold(
      appBar: PremiumAppBar(
        title: isEditing ? 'Edit Ministry' : 'New Ministry',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: MinistryAdminForm(
              existingMinistry: existingMinistry,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
