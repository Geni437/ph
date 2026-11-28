import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/sermon.dart';
import '../providers/bookmarked_sermons_provider.dart';
import '../providers/playback_history_provider.dart';
import '../widgets/sermon_card.dart';

/// History and Bookmarks as two tabs of one screen rather than two separate
/// screens/routes — both are just "lists of sermons filtered a certain
/// way," with no need for independent navigation entry points.
class MySermonsScreen extends StatefulWidget {
  const MySermonsScreen({super.key});

  @override
  State<MySermonsScreen> createState() => _MySermonsScreenState();
}

class _MySermonsScreenState extends State<MySermonsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PremiumScaffold(
      title: 'My Sermons',
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: const [
              Tab(text: 'History'),
              Tab(text: 'Bookmarks'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [_HistoryTab(), _BookmarksTab()],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTab extends ConsumerWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncHistory = ref.watch(playbackHistoryProvider);
    return asyncHistory.when(
      data: (history) {
        if (history.isEmpty) {
          return const _EmptyState(
            message: "You haven't watched or listened to anything yet.",
          );
        }
        return _SermonList(
          itemCount: history.length,
          itemBuilder: (context, index) => history[index].sermon,
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _EmptyState(
        message: "Couldn't load your history.",
        onRetry: () => ref.invalidate(playbackHistoryProvider),
      ),
    );
  }
}

class _BookmarksTab extends ConsumerWidget {
  const _BookmarksTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncBookmarks = ref.watch(bookmarkedSermonsProvider);
    return asyncBookmarks.when(
      data: (bookmarks) {
        if (bookmarks.isEmpty) {
          return const _EmptyState(
            message: "You haven't bookmarked any sermons yet.",
          );
        }
        return _SermonList(
          itemCount: bookmarks.length,
          itemBuilder: (context, index) => bookmarks[index],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _EmptyState(
        message: "Couldn't load your bookmarks.",
        onRetry: () => ref.invalidate(bookmarkedSermonsProvider),
      ),
    );
  }
}

class _SermonList extends StatelessWidget {
  const _SermonList({required this.itemCount, required this.itemBuilder});

  final int itemCount;
  final Sermon Function(BuildContext context, int index) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return MaxWidthCenter(
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: itemCount,
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final Sermon sermon = itemBuilder(context, index);
          return SermonCard(
            sermon: sermon,
            onTap: () => context.push(AppRoutes.sermonDetail(sermon.id)),
          );
        },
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
