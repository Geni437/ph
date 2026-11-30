import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/result.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/premium_toast.dart';
import '../../data/repositories/live_service_repository_impl.dart';
import '../../domain/entities/sermon.dart';
import '../../domain/entities/service_note.dart';
import '../providers/bookmarked_sermons_provider.dart';
import '../providers/live_service_providers.dart';
import '../providers/playback_history_provider.dart';
import '../widgets/sermon_card.dart';

/// History, Bookmarks and Notes as tabs of one screen. Notes are the ones a
/// member took while watching a live service.
class MySermonsScreen extends StatefulWidget {
  const MySermonsScreen({super.key});

  @override
  State<MySermonsScreen> createState() => _MySermonsScreenState();
}

class _MySermonsScreenState extends State<MySermonsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 3,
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
              Tab(text: 'Notes'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [_HistoryTab(), _BookmarksTab(), _NotesTab()],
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

const List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String _noteDate(ServiceNote note) {
  final DateTime d = (note.serviceDate ?? note.updatedAt).toLocal();
  return '${d.day} ${_months[d.month - 1]} ${d.year}';
}

/// Notes taken during live services, newest first.
class _NotesTab extends ConsumerWidget {
  const _NotesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncNotes = ref.watch(myServiceNotesProvider);
    return asyncNotes.when(
      data: (notes) {
        if (notes.isEmpty) {
          return const _EmptyState(
            message: "You haven't taken any notes yet. Open My notes while watching a live service.",
          );
        }
        final ColorScheme scheme = Theme.of(context).colorScheme;
        return MaxWidthCenter(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: notes.length,
            separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final ServiceNote note = notes[index];
              return Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
                  title: Text(
                    note.title.isEmpty ? 'Live service' : note.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    '${_noteDate(note)} · ${note.noteText.trim().replaceAll(RegExp(r'\s+'), ' ')}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  onTap: () => _openNote(context, ref, note),
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _EmptyState(
        message: "Couldn't load your notes. Sign in to see notes saved to your account.",
        onRetry: () => ref.invalidate(myServiceNotesProvider),
      ),
    );
  }

  Future<void> _openNote(BuildContext context, WidgetRef ref, ServiceNote note) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.title.isEmpty ? 'Live service' : note.title,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _noteDate(note),
                  style: Theme.of(
                    sheetContext,
                  ).textTheme.bodySmall?.copyWith(color: Theme.of(sheetContext).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.lg),
                SelectableText(note.noteText, style: Theme.of(sheetContext).textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.xl),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () async {
                      final result = await ref.read(liveServiceRepositoryProvider).deleteNote(note.id);
                      if (!sheetContext.mounted) return;
                      Navigator.of(sheetContext).pop();
                      ref.invalidate(myServiceNotesProvider);
                      if (context.mounted) {
                        showPremiumToast(context, result.isSuccess ? 'Note deleted' : "Couldn't delete the note");
                      }
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete note'),
                  ),
                ),
              ],
            ),
          ),
        ),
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
        separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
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
