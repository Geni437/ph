import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../ministries/domain/entities/ministry.dart';
import '../providers/admin_ministries_provider.dart';
import '../providers/ministry_delete_view_model.dart';

/// Every ministry — replaces the old generic table view with a screen
/// purpose-built for this content. Membership approvals stay a separate
/// "Approvals" flow reusing the existing member-facing browse/detail
/// screens (see `AdminRoutes.approvalsMinistries`); this screen is only
/// about the ministry's own content (name, description, schedule, etc).
class MinistriesAdminScreen extends ConsumerWidget {
  const MinistriesAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMinistries = ref.watch(adminMinistriesProvider);

    return Scaffold(
      appBar: PremiumAppBar(
        title: 'Ministries',
        actions: [
          IconButton(
            tooltip: 'Add Ministry',
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AdminRoutes.ministryNew),
          ),
        ],
      ),
      body: asyncMinistries.when(
        data: (ministries) {
          if (ministries.isEmpty) {
            return const _EmptyState(message: 'No ministries yet.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: ministries.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  _MinistryTile(ministry: ministries[index]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load ministries.",
          onRetry: () => ref.invalidate(adminMinistriesProvider),
        ),
      ),
    );
  }
}

class _MinistryTile extends ConsumerWidget {
  const _MinistryTile({required this.ministry});

  final Ministry ministry;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this ministry?',
      message:
          'This removes it from the app, including its membership requests. '
          'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref
          .read(ministryDeleteViewModelProvider(ministry.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeleting = ref.watch(
      ministryDeleteViewModelProvider(
        ministry.id,
      ).select((state) => state.isLoading),
    );

    return PremiumCard(
      onTap: () => context.push(
        AdminRoutes.ministryEdit(ministry.id),
        extra: ministry,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ministry.name,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (ministry.categoryName != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    ministry.categoryName!,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
