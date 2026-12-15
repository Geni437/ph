import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/failure_message.dart';
import '../../../core/error/result.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/testimonies/data/repositories/testimonies_repository_impl.dart';
import '../../../features/testimonies/domain/entities/testimony.dart';
import '../../../features/testimonies/presentation/providers/testimonies_providers.dart';
import '../../../features/testimonies/presentation/widgets/testimony_card.dart';
import '../../widgets/admin_desktop_toast.dart';
import '../../widgets/admin_form_dialog.dart';
import '../../widgets/admin_status_chip.dart';
import '../dashboard/dashboard_desktop_screen.dart' show shortDate;
import '../dashboard/dashboard_widgets.dart';
import 'testimony_admin_form.dart';

enum _Filter {
  published('Published'),
  drafts('Drafts'),
  all('All')
  ;

  const _Filter(this.label);

  final String label;

  bool matches(Testimony t) => switch (this) {
    _Filter.published => t.isPublished,
    _Filter.drafts => !t.isPublished,
    _Filter.all => true,
  };
}

/// Community → Testimonies: post what God has done, publish it, and see how
/// members responded.
class TestimoniesDesktopScreen extends ConsumerStatefulWidget {
  const TestimoniesDesktopScreen({super.key});

  @override
  ConsumerState<TestimoniesDesktopScreen> createState() => _TestimoniesDesktopScreenState();
}

class _TestimoniesDesktopScreenState extends ConsumerState<TestimoniesDesktopScreen> {
  _Filter _filter = _Filter.published;
  String? _selectedId;

  Future<void> _run(Future<Result<void>> Function() action, {required String done}) async {
    Result<void> result;
    try {
      result = await action();
    } on Failure catch (f) {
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
    ref.invalidate(adminTestimoniesProvider);
    showAdminDesktopToast(context, done);
  }

  Future<void> _openForm({Testimony? existing}) => showAdminFormDialog(
    context: context,
    title: existing == null ? 'New testimony' : 'Edit testimony',
    width: 560,
    child: TestimonyAdminForm(
      existing: existing,
      onSaved: () {
        Navigator.of(context).pop();
        ref.invalidate(adminTestimoniesProvider);
        showAdminDesktopToast(context, existing == null ? 'Testimony posted' : 'Testimony saved');
      },
    ),
  );

  Future<void> _delete(Testimony t) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this testimony?',
      message: 'Members will no longer see it, and its reactions are removed. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await _run(() => ref.read(testimoniesRepositoryProvider).delete(t.id), done: 'Testimony deleted');
    if (mounted) setState(() => _selectedId = null);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Testimony>> async = ref.watch(adminTestimoniesProvider);
    final List<Testimony> all = async.value ?? const [];
    final List<Testimony> shown = all.where(_filter.matches).toList();
    final Testimony? selected = all.where((t) => t.id == _selectedId).firstOrNull;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    final Widget list = DecoratedBox(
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
                    Text('Testimonies', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _openForm,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('New testimony'),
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
                        label: Text('${f.label}  ${all.where(f.matches).length}'),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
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
                      child: EmptyNote(error is Failure ? failureMessage(error) : "Couldn't load testimonies."),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(adminTestimoniesProvider),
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
                            ? 'No testimonies yet. Post one with New testimony; members see it once it is published.'
                            : 'Nothing here.',
                      ),
                    )
                  : ListView.separated(
                      itemCount: shown.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.6)),
                      itemBuilder: (_, i) => _Row(
                        testimony: shown[i],
                        selected: shown[i].id == _selectedId,
                        onTap: () => setState(() => _selectedId = shown[i].id),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );

    final Widget detail = selected == null
        ? const BoardCard(
            title: 'Testimony',
            child: EmptyNote('Choose a testimony to read it, edit it or publish it.'),
          )
        : _Detail(
            key: ValueKey(selected.id),
            testimony: selected,
            onEdit: () => _openForm(existing: selected),
            onPublish: (published) => _run(
              () => ref.read(testimoniesRepositoryProvider).setPublished(selected.id, published: published),
              done: published ? 'Published. Members see it now.' : 'Unpublished',
            ),
            onDelete: () => _delete(selected),
          );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 1000) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              SizedBox(height: 480, child: list),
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
              SizedBox(width: 520, child: SingleChildScrollView(child: detail)),
            ],
          ),
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.testimony, required this.selected, required this.onTap});

  final Testimony testimony;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Testimony t = testimony;
    return Material(
      color: selected ? scheme.primaryContainer.withValues(alpha: 0.5) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(width: 64, height: 48, child: TestimonyPicture(testimony: t)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(t.title, style: text.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                    if (!t.isPublished) ...[
                      const SizedBox(width: AppSpacing.sm),
                      const StatusChip('Draft'),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(shortDate(t.createdAt), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  Semantics(
                    label: '${t.hearts} loved, ${t.thumbs} encouraged',
                    excludeSemantics: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite_border, size: 14, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 2),
                        Text('${t.hearts}', style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                        const SizedBox(width: AppSpacing.sm),
                        Icon(Icons.thumb_up_outlined, size: 14, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 2),
                        Text('${t.thumbs}', style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.testimony,
    required this.onEdit,
    required this.onPublish,
    required this.onDelete,
    super.key,
  });

  final Testimony testimony;
  final VoidCallback onEdit;
  final ValueChanged<bool> onPublish;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Testimony t = testimony;
    return BoardCard(
      title: 'Testimony',
      trailing: t.isPublished
          ? const StatusChip('Published', tone: ChipTone.good)
          : const StatusChip('Draft', tone: ChipTone.warn),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(aspectRatio: 16 / 9, child: TestimonyPicture(testimony: t)),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(t.title, style: text.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${t.hearts} loved · ${t.thumbs} encouraged',
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          SelectableText(t.story, style: text.bodyMedium?.copyWith(height: 1.5)),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.tonal(onPressed: onEdit, child: const Text('Edit')),
              if (t.isPublished)
                OutlinedButton(
                  // The shared theme makes outlined buttons full width (phone forms).
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () => onPublish(false),
                  child: const Text('Unpublish'),
                )
              else
                FilledButton(onPressed: () => onPublish(true), child: const Text('Publish')),
              TextButton(
                onPressed: onDelete,
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                child: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
