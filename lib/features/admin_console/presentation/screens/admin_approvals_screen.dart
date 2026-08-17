import 'package:flutter/material.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../widgets/approval_queue_tiles.dart';

/// The Approvals sub-list — every reused review/moderation queue in one
/// place, reached from the Drawer's single "Approvals" entry instead of
/// each queue being its own top-level Drawer item. Reuses the exact
/// same row widgets the Overview dashboard's "Pending Approvals"
/// section shows, so the count logic isn't duplicated.
class AdminApprovalsScreen extends StatelessWidget {
  const AdminApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PremiumAppBar(title: 'Approvals'),
      body: MaxWidthCenter(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: const [
            PrayerRequestsQueueRow(),
            SizedBox(height: AppSpacing.xs),
            PrayerWallQueueRow(),
            SizedBox(height: AppSpacing.xs),
            DreamJournalQueueRow(),
            SizedBox(height: AppSpacing.xs),
            TestimoniesQueueRow(),
            SizedBox(height: AppSpacing.xs),
            MinistryMembershipQueueRow(),
          ],
        ),
      ),
    );
  }
}
