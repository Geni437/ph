import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../church_hub/domain/entities/daily_content.dart';
import '../../../church_hub/domain/entities/prayer_focus.dart';
import '../providers/admin_prophetic_content_provider.dart';
import '../providers/daily_content_delete_view_model.dart';
import '../providers/prayer_focus_delete_view_model.dart';

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _formatDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';

/// Two tabs, one for each "upgrade the existing card" content type — the
/// Daily Verse/Declaration and the Weekly Prayer Focus already shown on
/// the member dashboard. No new member-facing feed was added; this is
/// purely a proper authoring workflow for what already exists.
class PropheticContentAdminScreen extends StatelessWidget {
  const PropheticContentAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: PremiumAppBar(title: 'Prophetic Word & Daily Content'),
        body: Column(
          children: [
            TabBar(
              tabs: [
                Tab(text: 'Daily Verse & Declaration'),
                Tab(text: 'Weekly Prayer Focus'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [_DailyContentTab(), _PrayerFocusTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyContentTab extends ConsumerWidget {
  const _DailyContentTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncContent = ref.watch(adminDailyContentProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Entry',
        onPressed: () => context.push(AdminRoutes.dailyContentNew),
        child: const Icon(Icons.add),
      ),
      body: asyncContent.when(
        data: (entries) {
          if (entries.isEmpty) {
            return const _EmptyState(message: 'No entries yet.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: entries.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  _DailyContentTile(entry: entries[index]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load entries.",
          onRetry: () => ref.invalidate(adminDailyContentProvider),
        ),
      ),
    );
  }
}

class _DailyContentTile extends ConsumerWidget {
  const _DailyContentTile({required this.entry});

  final DailyContent entry;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this entry?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref
          .read(dailyContentDeleteViewModelProvider(entry.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeleting = ref.watch(
      dailyContentDeleteViewModelProvider(
        entry.id,
      ).select((state) => state.isLoading),
    );

    return PremiumCard(
      onTap: () => context.push(
        AdminRoutes.dailyContentEdit(entry.id),
        extra: entry,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${entry.kind == DailyContentKind.verse ? 'Verse' : 'Declaration'} · ${_formatDate(entry.contentDate)}',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  entry.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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

class _PrayerFocusTab extends ConsumerWidget {
  const _PrayerFocusTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncFocuses = ref.watch(adminPrayerFocusProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Prayer Focus',
        onPressed: () => context.push(AdminRoutes.prayerFocusNew),
        child: const Icon(Icons.add),
      ),
      body: asyncFocuses.when(
        data: (focuses) {
          if (focuses.isEmpty) {
            return const _EmptyState(message: 'No prayer focuses yet.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: focuses.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  _PrayerFocusTile(focus: focuses[index]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load prayer focuses.",
          onRetry: () => ref.invalidate(adminPrayerFocusProvider),
        ),
      ),
    );
  }
}

class _PrayerFocusTile extends ConsumerWidget {
  const _PrayerFocusTile({required this.focus});

  final PrayerFocus focus;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this prayer focus?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref
          .read(prayerFocusDeleteViewModelProvider(focus.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeleting = ref.watch(
      prayerFocusDeleteViewModelProvider(
        focus.id,
      ).select((state) => state.isLoading),
    );

    return PremiumCard(
      onTap: () => context.push(
        AdminRoutes.prayerFocusEdit(focus.id),
        extra: focus,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Week of ${_formatDate(focus.weekStart)}',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  focus.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
