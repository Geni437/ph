import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../church_hub/domain/entities/daily_content.dart';
import '../widgets/daily_content_admin_form.dart';

class DailyContentAdminFormScreen extends StatelessWidget {
  const DailyContentAdminFormScreen({this.existingContent, super.key});

  final DailyContent? existingContent;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingContent != null;
    return Scaffold(
      appBar: PremiumAppBar(title: isEditing ? 'Edit Entry' : 'New Entry'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: DailyContentAdminForm(
              existingContent: existingContent,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
