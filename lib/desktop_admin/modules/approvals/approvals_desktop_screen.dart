import 'package:flutter/material.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../features/admin_console/presentation/widgets/approval_queue_tiles.dart';

/// The 5 review/moderation queues in one place — the same shared
/// `*QueueRow` widgets Dashboard's "Pending Approvals" panel shows,
/// reused here at full width. Tapping a row still lands on the exact
/// same reused member-facing review screen mobile's own
/// `AdminApprovalsScreen` reuses (`PrayerRequestsReviewScreen`,
/// `PrayerWallScreen`, etc.) — those screens were never mobile-specific
/// to begin with, so there's nothing to redesign for desktop here.
class ApprovalsDesktopScreen extends StatelessWidget {
  const ApprovalsDesktopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 560,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Approvals', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              const PrayerRequestsQueueRow(),
              const SizedBox(height: AppSpacing.xs),
              const PrayerWallQueueRow(),
              const SizedBox(height: AppSpacing.xs),
              const DreamJournalQueueRow(),
              const SizedBox(height: AppSpacing.xs),
              const TestimoniesQueueRow(),
              const SizedBox(height: AppSpacing.xs),
              const MinistryMembershipQueueRow(),
            ],
          ),
        ),
      ),
    );
  }
}
