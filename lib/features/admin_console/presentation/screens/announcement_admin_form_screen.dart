import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../church_hub/domain/entities/announcement.dart';
import '../widgets/announcement_admin_form.dart';

class AnnouncementAdminFormScreen extends StatelessWidget {
  const AnnouncementAdminFormScreen({this.existingAnnouncement, super.key});

  final Announcement? existingAnnouncement;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingAnnouncement != null;
    return Scaffold(
      appBar: PremiumAppBar(
        title: isEditing ? 'Edit Announcement' : 'New Announcement',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: AnnouncementAdminForm(
              existingAnnouncement: existingAnnouncement,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
