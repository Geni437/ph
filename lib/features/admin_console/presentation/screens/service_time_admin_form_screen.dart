import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../church_hub/domain/entities/service_time.dart';
import '../widgets/service_time_admin_form.dart';

class ServiceTimeAdminFormScreen extends StatelessWidget {
  const ServiceTimeAdminFormScreen({this.existingServiceTime, super.key});

  final ServiceTime? existingServiceTime;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingServiceTime != null;
    return Scaffold(
      appBar: PremiumAppBar(
        title: isEditing ? 'Edit Service Time' : 'New Service Time',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: ServiceTimeAdminForm(
              existingServiceTime: existingServiceTime,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
