import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../widgets/admin_desktop_toast.dart';
import '../../widgets/admin_form_dialog.dart';
import '../dashboard/dashboard_desktop_screen.dart' show hhmm, shortDate;
import '../dashboard/dashboard_widgets.dart';
import 'prayer_watch_repository.dart';
import 'slot_grid.dart';
import 'watch_editor.dart';

/// Community → Prayer Watch: build a weekend watch, give every hour to a
/// member, write prayer points, publish, and follow it live.
class PrayerWatchScreen extends ConsumerStatefulWidget {
  const PrayerWatchScreen({this.pollStatus = true, super.key});

  /// Off in tests; on screen the live status refreshes every 15 seconds.
  final bool pollStatus;

  @override
  ConsumerState<PrayerWatchScreen> createState() => _PrayerWatchScreenState();
}

class _PrayerWatchScreenState extends ConsumerState<PrayerWatchScreen> {
  List<PwWatchRow>? _watches;
  Object? _error;
  String? _selectedId;
  List<PwSlotRow> _slots = const [];
  Map<String, PwSlotState> _states = const {};
  bool _loadingSlots = false;
  Timer? _poll;

  PrayerWatchRepository get _repo => ref.read(prayerWatchRepositoryProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_loadWatches());
    if (widget.pollStatus) {
      _poll = Timer.periodic(const Duration(seconds: 15), (_) => unawaited(_loadStatus()));
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _loadWatches() async {
    try {
      final List<PwWatchRow> w = await _repo.listWatches();
      if (mounted) {
        setState(() {
          _watches = w;
          _error = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _select(String id) async {
    setState(() {
      _selectedId = id;
      _loadingSlots = true;
    });
    final List<PwSlotRow> slots = await _repo.slotsOf(id);
    if (!mounted || _selectedId != id) return;
    setState(() {
      _slots = slots;
      _loadingSlots = false;
    });
    await _loadStatus();
  }

  Future<void> _loadStatus() async {
    final String? id = _selectedId;
    if (id == null) return;
    try {
      final Map<String, PwSlotState> s = await _repo.status(id);
      if (mounted && _selectedId == id) setState(() => _states = s);
    } on Object {
      // Status is a nice-to-have; the schedule still works without the server.
    }
  }

  /// Regenerates the slots; false when the office declined to remove assigned hours.
  Future<bool> _generate(String watchId) async {
    try {
      await _repo.generateSlots(watchId);
      return true;
    } on AssignedSlotsException catch (e) {
      if (!mounted) return false;
      final bool ok = await showAdminConfirmDialog(
        context,
        title: '${e.count} assigned ${e.count == 1 ? 'person' : 'people'} will lose their hour',
        message: 'The new times no longer include hours you already gave to people. Remove those hours and tell them?',
        confirmLabel: 'Remove their hours',
        isDestructive: true,
      );
      if (!ok) return false;
      await _repo.generateSlots(watchId, confirm: true);
      return true;
    }
  }

  Future<void> _openEditor({PwWatchRow? existing}) => showAdminFormDialog(
    context: context,
    title: existing == null ? 'New watch' : 'Edit watch',
    width: 560,
    child: WatchEditor(
      existing: existing,
      onSave: (draft) async {
        final PwWatchRow saved = await _repo.saveWatch(draft);
        if (!mounted) return;
        Navigator.of(context).pop();
        final bool applied = await _generate(saved.id);
        if (!applied && existing != null) {
          // Cancel leaves the watch exactly as it was, so its times still match its slots.
          await _repo.saveWatch(
            PwWatchDraft(
              id: existing.id,
              title: existing.title,
              focus: existing.focus,
              startsAt: existing.startsAt,
              endsAt: existing.endsAt,
              slotMinutes: existing.slotMinutes,
            ),
          );
        }
        await _loadWatches();
        await _select(saved.id);
        if (!mounted) return;
        showAdminDesktopToast(context, !applied ? 'No changes made' : existing == null ? 'Watch created' : 'Watch saved');
      },
    ),
  );

  Future<void> _assign(PwSlotRow slot) => showAdminFormDialog(
    context: context,
    title: 'Who prays ${shortDate(slot.startsAt)} ${hhmm(slot.startsAt)}?',
    child: MemberPicker(
      search: _repo.searchMembers,
      canClear: slot.member != null,
      onPick: (m) async {
        Navigator.of(context).pop();
        await _repo.assign(slot.id, m);
        if (_selectedId != null) await _select(_selectedId!);
      },
    ),
  );

  Future<void> _points(PwSlotRow slot) => showAdminFormDialog(
    context: context,
    title: 'Prayer points for ${hhmm(slot.startsAt)}',
    child: PointsEditor(
      initial: slot.points,
      onSave: (points) async {
        Navigator.of(context).pop();
        await _repo.savePoints(slot.id, points);
        if (_selectedId != null) await _select(_selectedId!);
        if (mounted) showAdminDesktopToast(context, 'Prayer points saved');
      },
    ),
  );

  Future<void> _publish(PwWatchRow w) async {
    final int open = _slots.where((s) => s.member == null).length;
    if (open > 0) {
      final bool ok = await showAdminConfirmDialog(
        context,
        title: 'Publish with $open open ${open == 1 ? 'hour' : 'hours'}?',
        message: 'Members will see the watch now. You can still assign the open hours after publishing.',
        confirmLabel: 'Publish',
      );
      if (!ok) return;
    }
    await _repo.publish(w.id);
    await _loadWatches();
    if (mounted) showAdminDesktopToast(context, 'Watch published');
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final PwWatchRow? selected = _watches?.where((w) => w.id == _selectedId).firstOrNull;

    final Widget list = BoardCard(
      title: 'Watches',
      trailing: FilledButton.icon(onPressed: _openEditor, icon: const Icon(Icons.add, size: 18), label: const Text('New watch')),
      child: switch ((_watches, _error)) {
        (_, final Object e) => EmptyNote('Could not load watches: $e'),
        (null, _) => const LoadingRows(),
        (final List<PwWatchRow> w, _) when w.isEmpty => const EmptyNote('No watches yet. Create the first weekend watch.'),
        (final List<PwWatchRow> w, _) => Column(
          children: [
            for (final PwWatchRow x in w)
              ListTile(
                selected: x.id == _selectedId,
                title: Text(x.title),
                subtitle: Text('${shortDate(x.startsAt)} ${hhmm(x.startsAt)} to ${shortDate(x.endsAt)} ${hhmm(x.endsAt)}'),
                trailing: Text(x.published ? 'Published' : 'Draft', style: text.labelMedium),
                onTap: () => _select(x.id),
              ),
          ],
        ),
      },
    );

    final Widget detail = selected == null
        ? const BoardCard(title: 'Watch', child: EmptyNote('Choose a watch to assign its hours, or create a new one.'))
        : BoardCard(
            title: selected.title,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton(onPressed: () => _openEditor(existing: selected), child: const Text('Edit')),
                const SizedBox(width: AppSpacing.sm),
                if (selected.published)
                  Text('Published', style: text.labelLarge?.copyWith(color: scheme.primary))
                else
                  FilledButton(onPressed: () => _publish(selected), child: const Text('Publish')),
              ],
            ),
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Text(
                    '${_slots.where((s) => s.member != null).length} of ${_slots.length} hours assigned'
                    '${selected.focus == null ? '' : ' · ${selected.focus}'}',
                    style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                if (_loadingSlots)
                  const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LoadingRows())
                else
                  SlotGrid(slots: _slots, states: _states, onAssign: _assign, onPoints: _points),
              ],
            ),
          );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 1100) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [list, const SizedBox(height: AppSpacing.lg), detail],
          );
        }
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 440, child: SingleChildScrollView(child: list)),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: SingleChildScrollView(child: detail)),
            ],
          ),
        );
      },
    );
  }
}
