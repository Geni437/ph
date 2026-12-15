import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/failure_message.dart';
import '../../../core/error/result.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../features/auth/presentation/providers/current_user_id_provider.dart';
import '../../../features/prayer/data/repositories/prayer_repository_impl.dart';
import '../../../features/prayer/domain/entities/admin_prayer_request.dart';
import '../../../features/prayer/domain/entities/prayer_request.dart';
import '../../../features/prayer/presentation/providers/prayer_providers.dart';
import '../../widgets/admin_desktop_toast.dart';
import '../../widgets/admin_field.dart';
import '../../widgets/admin_status_chip.dart';
import '../dashboard/dashboard_desktop_screen.dart' show hhmm, shortDate;
import '../dashboard/dashboard_widgets.dart';

enum _Filter {
  pending('Pending'),
  answered('Answered'),
  all('All'),
  wall('On the wall')
  ;

  const _Filter(this.label);

  final String label;

  bool matches(PrayerRequest r) => switch (this) {
    _Filter.pending => r.status == PrayerStatus.pending,
    _Filter.answered => r.status == PrayerStatus.answered,
    _Filter.all => true,
    _Filter.wall => r.shareOnWall && !r.wallHidden,
  };
}

/// Community → Prayer: every request with who asked (pastors always see the
/// name), a reply the member reads under My requests, Pending/Answered, and
/// hiding a request from the community wall.
class PrayerDesktopScreen extends ConsumerStatefulWidget {
  const PrayerDesktopScreen({super.key});

  @override
  ConsumerState<PrayerDesktopScreen> createState() => _PrayerDesktopScreenState();
}

class _PrayerDesktopScreenState extends ConsumerState<PrayerDesktopScreen> {
  _Filter _filter = _Filter.pending;
  String? _selectedId;

  Future<void> _run(Future<Result<void>> Function() action, {required String done}) async {
    Result<void> result;
    try {
      result = await action();
    } on Failure catch (f) {
      // e.g. the session ended, so currentUserIdProvider throws.
      result = Result.failure(f);
    } on Object catch (e) {
      result = Result.failure(Failure.unexpected(message: e.toString()));
    }
    if (!mounted) return;
    final Failure? failure = result.failureOrNull;
    if (failure != null) {
      showAdminDesktopToast(context, failureMessage(failure), isError: true);
      return;
    }
    ref.invalidate(adminPrayerRequestsProvider);
    showAdminDesktopToast(context, done);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<AdminPrayerRequest>> async = ref.watch(adminPrayerRequestsProvider);
    final List<AdminPrayerRequest> all = async.value ?? const [];
    final List<AdminPrayerRequest> shown = all.where((r) => _filter.matches(r.request)).toList();
    final AdminPrayerRequest? selected = all.where((r) => r.request.id == _selectedId).firstOrNull;

    final Widget list = _ListPanel(
      async: async,
      all: all,
      shown: shown,
      filter: _filter,
      selectedId: _selectedId,
      onFilter: (f) => setState(() => _filter = f),
      onSelect: (id) => setState(() => _selectedId = id),
    );
    final Widget detail = selected == null
        ? const BoardCard(
            title: 'Request',
            child: EmptyNote('Choose a request to read it, reply and mark it answered.'),
          )
        : _Detail(key: ValueKey(selected.request.id), item: selected, run: _run);

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 1000) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              SizedBox(height: 520, child: list),
              const SizedBox(height: AppSpacing.lg),
              detail,
            ],
          );
        }
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: list),
              const SizedBox(width: AppSpacing.lg),
              SizedBox(width: 480, child: SingleChildScrollView(child: detail)),
            ],
          ),
        );
      },
    );
  }
}

class _ListPanel extends ConsumerWidget {
  const _ListPanel({
    required this.async,
    required this.all,
    required this.shown,
    required this.filter,
    required this.selectedId,
    required this.onFilter,
    required this.onSelect,
  });

  final AsyncValue<List<AdminPrayerRequest>> async;
  final List<AdminPrayerRequest> all;
  final List<AdminPrayerRequest> shown;
  final _Filter filter;
  final String? selectedId;
  final ValueChanged<_Filter> onFilter;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final int thisWeek = all.where((r) => DateTime.now().difference(r.request.createdAt).inDays < 7).length;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? scheme.surfaceContainer
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Prayer requests', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    if (async.hasValue)
                      Text(
                        '${all.length} in total · $thisWeek this week',
                        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final _Filter f in _Filter.values)
                      ChoiceChip(
                        label: Text('${f.label}  ${all.where((r) => f.matches(r.request)).length}'),
                        selected: filter == f,
                        onSelected: (_) => onFilter(f),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: scheme.outlineVariant),
          Expanded(
            child: async.when(
              loading: () => const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LoadingRows()),
              error: (error, _) => Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: EmptyNote(error is Failure ? failureMessage(error) : "Couldn't load prayer requests."),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(adminPrayerRequestsProvider),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
              data: (_) => shown.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: EmptyNote(
                        all.isEmpty
                            ? 'No prayer requests yet. Requests members send from the app appear here.'
                            : 'Nothing here right now.',
                        positive: all.isNotEmpty && filter == _Filter.pending,
                      ),
                    )
                  : ListView.separated(
                      itemCount: shown.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.6)),
                      itemBuilder: (_, i) => _Row(
                        item: shown[i],
                        selected: shown[i].request.id == selectedId,
                        showStatus: filter == _Filter.all || filter == _Filter.wall,
                        onTap: () => onSelect(shown[i].request.id),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item, required this.selected, required this.showStatus, required this.onTap});

  final AdminPrayerRequest item;
  final bool selected;
  final bool showStatus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final PrayerRequest r = item.request;
    return Material(
      color: selected ? scheme.primaryContainer.withValues(alpha: 0.5) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.askerName ?? 'A member',
                            style: text.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (r.isAnonymous) ...[
                          const SizedBox(width: AppSpacing.sm),
                          const StatusChip('Anonymous to members', icon: Icons.visibility_off_outlined),
                        ],
                        if (r.shareOnWall && !r.wallHidden) ...[
                          const SizedBox(width: AppSpacing.sm),
                          const StatusChip('Shared on the wall', tone: ChipTone.accent, icon: Icons.groups_outlined),
                        ],
                        if (showStatus) ...[
                          const SizedBox(width: AppSpacing.sm),
                          StatusChip(
                            r.status.label,
                            tone: r.status == PrayerStatus.answered ? ChipTone.good : ChipTone.warn,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    '${shortDate(r.createdAt)}, ${hhmm(r.createdAt)}',
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                r.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(height: 1.4),
              ),
              if (r.shareOnWall || r.adminReply != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  [if (r.shareOnWall) '${r.prayedCount} prayed', if (r.adminReply != null) 'Replied'].join(' · '),
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Detail extends ConsumerStatefulWidget {
  const _Detail({required this.item, required this.run, super.key});

  final AdminPrayerRequest item;
  final Future<void> Function(Future<Result<void>> Function() action, {required String done}) run;

  @override
  ConsumerState<_Detail> createState() => _DetailState();
}

class _DetailState extends ConsumerState<_Detail> {
  late final TextEditingController _reply = TextEditingController(text: widget.item.request.adminReply ?? '');

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final PrayerRequest r = widget.item.request;
    final repo = ref.read(prayerRepositoryProvider);
    final bool answered = r.status == PrayerStatus.answered;
    final String audience = !r.shareOnWall
        ? 'Pastors only'
        : r.wallHidden
        ? 'Hidden from the wall · ${r.prayedCount} prayed'
        : 'Shared on the wall · ${r.prayedCount} prayed';
    return BoardCard(
      title: 'Request',
      trailing: StatusChip(r.status.label, tone: answered ? ChipTone.good : ChipTone.warn),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.item.askerName ?? 'A member', style: text.titleMedium),
          if (widget.item.askerPhone != null)
            SelectableText(widget.item.askerPhone!, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              if (r.isAnonymous)
                const Tooltip(
                  message: 'Other members see "Anonymous"; only the pastors see the name.',
                  child: StatusChip('Anonymous to members', icon: Icons.visibility_off_outlined),
                ),
              StatusChip(audience, icon: r.shareOnWall ? Icons.groups_outlined : Icons.lock_outline),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Asked ${shortDate(r.createdAt)}, ${hhmm(r.createdAt)}',
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xs),
          SelectableText(r.message, style: text.bodyMedium?.copyWith(height: 1.5)),
          const SizedBox(height: AppSpacing.lg),
          AdminField(
            label: 'Reply to the member',
            controller: _reply,
            maxLines: 4,
            helper: 'They read this under My requests in the app.',
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton(
                onPressed: () => widget.run(
                  () => repo.reply(r.id, _reply.text, ref.read(currentUserIdProvider)),
                  done: 'Reply saved. The member sees it now.',
                ),
                child: const Text('Save reply'),
              ),
              if (answered)
                OutlinedButton(
                  // The shared theme makes outlined buttons full width (phone forms).
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () =>
                      widget.run(() => repo.setStatus(r.id, PrayerStatus.pending), done: 'Moved back to pending'),
                  child: const Text('Move back to pending'),
                )
              else
                FilledButton.tonal(
                  onPressed: () =>
                      widget.run(() => repo.setStatus(r.id, PrayerStatus.answered), done: 'Marked answered'),
                  child: const Text('Mark answered'),
                ),
              if (r.shareOnWall)
                TextButton(
                  onPressed: () => widget.run(
                    () => repo.setWallHidden(r.id, hidden: !r.wallHidden),
                    done: r.wallHidden ? 'Back on the wall' : 'Hidden from the wall',
                  ),
                  child: Text(r.wallHidden ? 'Show on the wall' : 'Hide from the wall'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
