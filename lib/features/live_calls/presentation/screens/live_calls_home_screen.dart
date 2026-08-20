import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_scaffold.dart';

/// Phase 1 landing for Live Calls — 1-on-1 requests only. Group session
/// browsing joins this screen in a later phase without changing its
/// shape (a list above this same CTA card).
class LiveCallsHomeScreen extends StatelessWidget {
  const LiveCallsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return PremiumScaffold(
      title: 'Live Calls',
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PremiumCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Request a private call', style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Speak one-on-one with a pastor, minister, or counsellor '
                        'at a time that works for you.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      PremiumButton(
                        label: 'Request a Call',
                        onPressed: () => context.push(AppRoutes.liveCallsNew),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                PremiumButton(
                  label: 'My Calls',
                  variant: PremiumButtonVariant.tertiary,
                  onPressed: () => context.push(AppRoutes.liveCallsMy),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
