import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../church_hub/domain/entities/prayer_focus.dart';
import '../widgets/prayer_focus_admin_form.dart';

class PrayerFocusAdminFormScreen extends StatelessWidget {
  const PrayerFocusAdminFormScreen({this.existingFocus, super.key});

  final PrayerFocus? existingFocus;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingFocus != null;
    return Scaffold(
      appBar: PremiumAppBar(
        title: isEditing ? 'Edit Prayer Focus' : 'New Prayer Focus',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: PrayerFocusAdminForm(
              existingFocus: existingFocus,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
