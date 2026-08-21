import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../live_calls/domain/entities/group_call.dart';
import '../../domain/group_call_prefill.dart';
import '../widgets/group_call_admin_form.dart';

class GroupCallAdminFormScreen extends StatelessWidget {
  const GroupCallAdminFormScreen({this.existingGroupCall, this.prefill, super.key});

  final GroupCall? existingGroupCall;
  final GroupCallPrefill? prefill;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingGroupCall != null;
    return Scaffold(
      appBar: PremiumAppBar(title: isEditing ? 'Edit Session' : 'New Group Session'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: GroupCallAdminForm(
              existingGroupCall: existingGroupCall,
              prefill: prefill,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
