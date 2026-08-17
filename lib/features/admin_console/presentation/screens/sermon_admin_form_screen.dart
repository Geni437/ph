import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../live_church/domain/entities/sermon.dart';
import '../widgets/sermon_admin_form.dart';

class SermonAdminFormScreen extends StatelessWidget {
  const SermonAdminFormScreen({this.existingSermon, super.key});

  final Sermon? existingSermon;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingSermon != null;
    return Scaffold(
      appBar: PremiumAppBar(
        title: isEditing ? 'Edit Sermon' : 'New Sermon or Podcast',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: SermonAdminForm(
              existingSermon: existingSermon,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
