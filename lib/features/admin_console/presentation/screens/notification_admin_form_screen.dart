import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/app_notification.dart';
import '../widgets/notification_admin_form.dart';

class NotificationAdminFormScreen extends StatelessWidget {
  const NotificationAdminFormScreen({this.existingNotification, super.key});

  final AppNotification? existingNotification;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingNotification != null;
    return Scaffold(
      appBar: PremiumAppBar(
        title: isEditing ? 'Edit Notification' : 'New Notification',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: NotificationAdminForm(
              existingNotification: existingNotification,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
