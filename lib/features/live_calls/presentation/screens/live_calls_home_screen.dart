import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/call_lifecycle_stage.dart';
import '../../domain/entities/group_call.dart';
import '../providers/group_calls_provider.dart';
import '../widgets/group_call_card.dart';

class LiveCallsHomeScreen extends ConsumerWidget {
  const LiveCallsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final asyncGroupCalls = ref.watch(groupCallsProvider);

    return PremiumScaffold(
      title: 'Live Calls',
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Group Sessions', style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                asyncGroupCalls.when(
                  data: (sessions) {
                    final List<GroupCall> upcoming = sessions
                        .where(
                          (s) =>
                              s.stage == CallLifecycleStage.upcoming ||
                              s.stage == CallLifecycleStage.active,
                        )
                        .toList();
                    if (upcoming.isEmpty) {
                      return Text(
                        'No group sessions scheduled right now.',
                        style: textTheme.bodySmall,
                      );
                    }
                    return Column(
                      children: [
                        for (final session in upcoming) ...[
                          GroupCallCard(groupCall: session),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => Text(
                    "Couldn't load group sessions.",
                    style: textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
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
