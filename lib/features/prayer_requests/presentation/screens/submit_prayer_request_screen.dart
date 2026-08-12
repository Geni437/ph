import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';
import '../providers/is_any_ministry_leader_provider.dart';
import '../widgets/prayer_request_form.dart';

class SubmitPrayerRequestScreen extends ConsumerWidget {
  const SubmitPrayerRequestScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isAdmin =
        ref.watch(currentProfileProvider).value?.role == UserRole.admin;
    final bool isLeader = ref.watch(isAnyMinistryLeaderProvider);
    final bool showReviewEntry = isAdmin || isLeader;

    return Scaffold(
      appBar: PremiumAppBar(
        title: 'Prayer Requests',
        actions: [
          if (showReviewEntry)
            IconButton(
              tooltip: 'Review Requests',
              icon: const Icon(Icons.fact_check_outlined),
              onPressed: () => context.push(AppRoutes.prayerRequestsReview),
            ),
          IconButton(
            tooltip: 'My Requests',
            icon: const Icon(Icons.history),
            onPressed: () => context.push(AppRoutes.myPrayerRequests),
          ),
        ],
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(child: PrayerRequestForm()),
        ),
      ),
    );
  }
}
