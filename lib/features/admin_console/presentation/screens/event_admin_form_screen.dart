import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../events/domain/entities/event.dart';
import '../widgets/event_admin_form.dart';

class EventAdminFormScreen extends StatelessWidget {
  const EventAdminFormScreen({this.existingEvent, super.key});

  final Event? existingEvent;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingEvent != null;
    return Scaffold(
      appBar: PremiumAppBar(title: isEditing ? 'Edit Event' : 'New Event'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: EventAdminForm(
              existingEvent: existingEvent,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
