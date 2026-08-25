import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../church_hub/domain/entities/live_tv_program.dart';
import '../../../church_hub/domain/entities/service_time.dart';
import '../providers/admin_live_stream_provider.dart';
import '../providers/live_tv_program_delete_view_model.dart';
import '../providers/service_time_delete_view_model.dart';
import '../widgets/live_stream_control_card.dart';

const List<String> _weekdayLabels = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
];

/// Live TV: the live stream control (a true singleton row, edited
/// inline), its weekly program guide (full CRUD — what airs when, and
/// which slots are live-broadcast vs. pre-scheduled), and the
/// pre-existing general Service Times list (unchanged, kept for
/// whatever else it's used for) — all in one place since an admin
/// managing "what's on Live TV" needs the stream control and the
/// program guide together.
class LiveStreamServiceTimesAdminScreen extends ConsumerWidget {
  const LiveStreamServiceTimesAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncStatus = ref.watch(adminLiveStreamStatusProvider);
    final asyncPrograms = ref.watch(adminLiveTvProgramsProvider);
    final asyncServiceTimes = ref.watch(adminServiceTimesProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'Live TV'),
      body: MaxWidthCenter(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            asyncStatus.when(
              data: (status) => LiveStreamControlCard(status: status),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Text(
                "Couldn't load live stream status.",
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    "This Week's Program",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Add Program Slot',
                  icon: const Icon(Icons.add),
                  onPressed: () => context.push(AdminRoutes.liveTvProgramNew),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            asyncPrograms.when(
              data: (programs) {
                if (programs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Text('No program slots yet.'),
                  );
                }
                return Column(
                  children: [
                    for (final program in programs) ...[
                      _LiveTvProgramTile(program: program),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Text(
                "Couldn't load the program guide.",
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: Text('Service Times', style: Theme.of(context).textTheme.titleMedium),
                ),
                IconButton(
                  tooltip: 'Add Service Time',
                  icon: const Icon(Icons.add),
                  onPressed: () => context.push(AdminRoutes.serviceTimeNew),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            asyncServiceTimes.when(
              data: (times) {
                if (times.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Text('No service times yet.'),
                  );
                }
                return Column(
                  children: [
                    for (final time in times) ...[
                      _ServiceTimeTile(serviceTime: time),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Text(
                "Couldn't load service times.",
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveTvProgramTile extends ConsumerWidget {
  const _LiveTvProgramTile({required this.program});

  final LiveTvProgram program;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this program slot?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref
          .read(liveTvProgramDeleteViewModelProvider(program.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeleting = ref.watch(
      liveTvProgramDeleteViewModelProvider(
        program.id,
      ).select((state) => state.isLoading),
    );
    final String timeRange = program.endTime == null
        ? program.startTime.substring(0, 5)
        : '${program.startTime.substring(0, 5)}–${program.endTime!.substring(0, 5)}';

    return PremiumCard(
      onTap: () => context.push(
        AdminRoutes.liveTvProgramEdit(program.id),
        extra: program,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${program.title}${program.isActive ? '' : ' (inactive)'}',
                        style: textTheme.titleSmall,
                      ),
                    ),
                    if (program.isLive) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.error,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'LIVE',
                          style: textTheme.labelSmall?.copyWith(color: scheme.onError),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${_weekdayLabels[program.dayOfWeek]} · $timeRange',
                  style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isDeleting)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            IconButton(
              tooltip: 'Delete',
              icon: Icon(Icons.delete_outline, color: scheme.error),
              onPressed: () => _confirmDelete(context, ref),
            ),
        ],
      ),
    );
  }
}

class _ServiceTimeTile extends ConsumerWidget {
  const _ServiceTimeTile({required this.serviceTime});

  final ServiceTime serviceTime;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this service time?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref
          .read(serviceTimeDeleteViewModelProvider(serviceTime.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeleting = ref.watch(
      serviceTimeDeleteViewModelProvider(
        serviceTime.id,
      ).select((state) => state.isLoading),
    );

    return PremiumCard(
      onTap: () => context.push(
        AdminRoutes.serviceTimeEdit(serviceTime.id),
        extra: serviceTime,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${serviceTime.label}${serviceTime.isActive ? '' : ' (inactive)'}',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${_weekdayLabels[serviceTime.dayOfWeek]} · '
                  '${serviceTime.startTime.substring(0, 5)}'
                  '${serviceTime.location != null ? ' · ${serviceTime.location}' : ''}',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isDeleting)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            IconButton(
              tooltip: 'Delete',
              icon: Icon(Icons.delete_outline, color: scheme.error),
              onPressed: () => _confirmDelete(context, ref),
            ),
        ],
      ),
    );
  }
}
