import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/failure_message.dart';
import '../../../core/error/result.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/events/data/repositories/events_repository_impl.dart';
import '../../../features/events/domain/entities/church_event.dart';
import '../../../features/events/domain/entities/event_attendee.dart';
import '../../../features/events/presentation/event_dates.dart';
import '../../../features/events/presentation/providers/events_providers.dart';
import '../../widgets/admin_desktop_toast.dart';
import '../../widgets/admin_form_dialog.dart';
import '../../widgets/admin_status_chip.dart';
import '../dashboard/dashboard_desktop_screen.dart' show hhmm, shortDate;
import '../dashboard/dashboard_widgets.dart';
import 'attendees_csv.dart';
import 'event_admin_form.dart';

enum _Filter {
  upcoming('Upcoming'),
  past('Past'),
  drafts('Drafts')
  ;

  const _Filter(this.label);

  final String label;

  bool matches(ChurchEvent e, DateTime now) => switch (this) {
    _Filter.upcoming => e.isPublished && !e.hasEnded(now),
    _Filter.past => e.hasEnded(now),
    _Filter.drafts => !e.isPublished && !e.hasEnded(now),
  };
}

/// Community → Events: create, publish and edit events; see who answered,
/// tick who came, and export the list.
class EventsDesktopScreen extends ConsumerStatefulWidget {
  const EventsDesktopScreen({super.key});

  @override
  ConsumerState<EventsDesktopScreen> createState() => _EventsDesktopScreenState();
}

class _EventsDesktopScreenState extends ConsumerState<EventsDesktopScreen> {
  _Filter _filter = _Filter.upcoming;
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
    ref.invalidate(adminEventsProvider);
    if (_selectedId != null) ref.invalidate(eventAttendeesProvider(_selectedId!));
    showAdminDesktopToast(context, done);
  }

  Future<void> _openForm({ChurchEvent? existing}) => showAdminFormDialog(
    context: context,
    title: existing == null ? 'New event' : 'Edit event',
    width: 560,
    child: EventAdminForm(
      existing: existing,
      onSaved: () {
        Navigator.of(context).pop();
        ref.invalidate(adminEventsProvider);
        showAdminDesktopToast(context, existing == null ? 'Event created' : 'Event saved');
      },
    ),
  );

  Future<void> _delete(ChurchEvent e) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this event?',
      message: 'Members will no longer see it, and its answers are removed. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await _run(() => ref.read(eventsRepositoryProvider).deleteEvent(e.id), done: 'Event deleted');
    if (mounted) setState(() => _selectedId = null);
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final AsyncValue<List<ChurchEvent>> async = ref.watch(adminEventsProvider);
    final List<ChurchEvent> all = async.value ?? const [];
    final List<ChurchEvent> shown = all.where((e) => _filter.matches(e, now)).toList()
      ..sort(
        (a, b) => _filter == _Filter.past ? b.startsAt.compareTo(a.startsAt) : a.startsAt.compareTo(b.startsAt),
      );
    final ChurchEvent? selected = all.where((e) => e.id == _selectedId).firstOrNull;

    final Widget list = _ListPanel(
      async: async,
      all: all,
      shown: shown,
      filter: _filter,
      now: now,
      selectedId: _selectedId,
      onFilter: (f) => setState(() => _filter = f),
      onSelect: (id) => setState(() => _selectedId = id),
      onNew: _openForm,
    );
    final Widget detail = selected == null
        ? const BoardCard(
            title: 'Event',
            child: EmptyNote('Choose an event to see who is coming, or create a new one.'),
          )
        : _Detail(
            key: ValueKey(selected.id),
            event: selected,
            run: _run,
            onEdit: () => _openForm(existing: selected),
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
              SizedBox(width: 560, child: SingleChildScrollView(child: detail)),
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
    required this.now,
    required this.selectedId,
    required this.onFilter,
    required this.onSelect,
    required this.onNew,
  });

  final AsyncValue<List<ChurchEvent>> async;
  final List<ChurchEvent> all;
  final List<ChurchEvent> shown;
  final _Filter filter;
  final DateTime now;
  final String? selectedId;
  final ValueChanged<_Filter> onFilter;
  final ValueChanged<String> onSelect;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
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
                    Text('Events', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: onNew,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('New event'),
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
                        label: Text('${f.label}  ${all.where((e) => f.matches(e, now)).length}'),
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
                    Expanded(child: EmptyNote(error is Failure ? failureMessage(error) : "Couldn't load events.")),
                    TextButton(onPressed: () => ref.invalidate(adminEventsProvider), child: const Text('Try again')),
                  ],
                ),
              ),
              data: (_) => shown.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: EmptyNote(switch (filter) {
                        _Filter.upcoming =>
                          all.isEmpty
                              ? 'No events yet. Create one with New event; members see it once it is published.'
                              : 'Nothing published coming up.',
                        _Filter.past => 'No past events yet.',
                        _Filter.drafts => 'No drafts.',
                      }),
                    )
                  : ListView.separated(
                      itemCount: shown.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.6)),
                      itemBuilder: (_, i) => _Row(
                        event: shown[i],
                        selected: shown[i].id == selectedId,
                        onTap: () => onSelect(shown[i].id),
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
  const _Row({required this.event, required this.selected, required this.onTap});

  final ChurchEvent event;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? place = event.place;
    return Material(
      color: selected ? scheme.primaryContainer.withValues(alpha: 0.5) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              _DateBlock(date: event.startsAt),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(event.title, style: text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        if (!event.isPublished) ...[
                          const SizedBox(width: AppSpacing.sm),
                          const StatusChip('Draft', tone: ChipTone.neutral),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [clock(event.startsAt), if (place != null) place].join(' · '),
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                event.guestCount > 0
                    ? '${event.goingCount} going +${event.guestCount}'
                    : '${event.goingCount} going',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateBlock extends StatelessWidget {
  const _DateBlock({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String month = monthYear(date).substring(0, 3).toUpperCase();
    return Container(
      width: 48,
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(month, style: text.labelSmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700)),
          Text('${date.day}', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.event, required this.run, required this.onEdit, required this.onDelete, super.key});

  final ChurchEvent event;
  final Future<void> Function(Future<Result<void>> Function() action, {required String done}) run;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  Future<void> _export(BuildContext context, List<EventAttendee> attendees) async {
    final String safe = event.title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '').trim();
    final FileSaveLocation? where = await getSaveLocation(
      suggestedName: '$safe attendees.csv',
      acceptedTypeGroups: const [
        XTypeGroup(label: 'CSV', extensions: ['csv']),
      ],
    );
    if (where == null) return;
    try {
      await File(where.path).writeAsString(attendeesCsv(attendees));
      if (context.mounted) showAdminDesktopToast(context, 'Saved ${attendees.length} answers to CSV');
    } on Object catch (e) {
      if (context.mounted) showAdminDesktopToast(context, "Couldn't save the file: $e", isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final repo = ref.read(eventsRepositoryProvider);
    final bool ended = event.hasEnded(DateTime.now());
    final AsyncValue<List<EventAttendee>> attendees = ref.watch(eventAttendeesProvider(event.id));
    final String? place = event.place;
    final String? street = event.address?.trim();

    return BoardCard(
      title: 'Event',
      trailing: ended
          ? const StatusChip('Ended', tone: ChipTone.neutral)
          : event.isPublished
          ? const StatusChip('Published', tone: ChipTone.good)
          : const StatusChip('Draft', tone: ChipTone.warn),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(event.title, style: text.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(whenLine(event), style: text.bodyMedium),
          if (place != null) Text(place, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          if (street != null && street.isNotEmpty && street != place)
            Text(street, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.tonal(onPressed: onEdit, child: const Text('Edit')),
              if (event.isPublished)
                OutlinedButton(
                  // The shared theme makes outlined buttons full width (phone forms).
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () => run(() => repo.setPublished(event.id, published: false), done: 'Unpublished'),
                  child: const Text('Unpublish'),
                )
              else
                FilledButton(
                  onPressed: () => run(
                    () => repo.setPublished(event.id, published: true),
                    done: 'Published. Members see it now.',
                  ),
                  child: const Text('Publish'),
                ),
              TextButton(
                onPressed: onDelete,
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                child: const Text('Delete'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: AppSpacing.md),
          attendees.when(
            loading: () => const LoadingRows(),
            error: (error, _) => Row(
              children: [
                Expanded(child: EmptyNote(error is Failure ? failureMessage(error) : "Couldn't load who answered.")),
                TextButton(
                  onPressed: () => ref.invalidate(eventAttendeesProvider(event.id)),
                  child: const Text('Try again'),
                ),
              ],
            ),
            data: (list) {
              final List<EventAttendee> going = list.where((a) => a.status == RsvpStatus.going).toList();
              final int guests = going.fold(0, (sum, a) => sum + a.guestCount);
              final int came = list.where((a) => a.attended).length;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "${going.length} going · ${list.length - going.length} can't go · $guests guests · $came came",
                          style: text.titleSmall,
                        ),
                      ),
                      if (list.isNotEmpty)
                        TextButton.icon(
                          onPressed: () => _export(context, list),
                          icon: const Icon(Icons.download_outlined, size: 18),
                          label: const Text('Export CSV'),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (list.isEmpty)
                    EmptyNote(
                      event.isPublished ? 'No answers yet.' : 'Publish the event so members can answer.',
                    )
                  else
                    for (final EventAttendee a in list)
                      _AttendeeRow(
                        attendee: a,
                        onCame: (v) => run(
                          () => repo.setAttended(a.rsvpId, attended: v),
                          done: v ? '${a.name} came' : 'Unticked ${a.name}',
                        ),
                      ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AttendeeRow extends StatelessWidget {
  const _AttendeeRow({required this.attendee, required this.onCame});

  final EventAttendee attendee;
  final ValueChanged<bool> onCame;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final EventAttendee a = attendee;
    final bool going = a.status == RsvpStatus.going;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Tooltip(
            message: 'Came: ${a.name}',
            child: Checkbox(value: a.attended, onChanged: (v) => onCame(v ?? false)),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.name, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                if (a.phone != null || a.email != null)
                  SelectableText(
                    [if (a.phone != null) a.phone!, if (a.email != null) a.email!].join(' · '),
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          StatusChip(
            going ? (a.guestCount > 0 ? 'Going +${a.guestCount}' : 'Going') : "Can't go",
            tone: going ? ChipTone.good : ChipTone.neutral,
          ),
          const SizedBox(width: AppSpacing.md),
          SizedBox(
            width: 96,
            child: Text(
              '${shortDate(a.answeredAt)}, ${hhmm(a.answeredAt)}',
              textAlign: TextAlign.right,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
