import 'package:flutter/material.dart';

import '../../../core/theming/app_spacing.dart';
import '../dashboard/dashboard_desktop_screen.dart' show hhmm, shortDate;
import 'prayer_watch_repository.dart';

/// The watch's slots, grouped under the night watches, with who prays,
/// their prayer points and the live status.
class SlotGrid extends StatelessWidget {
  const SlotGrid({
    required this.slots,
    required this.states,
    required this.onAssign,
    required this.onPoints,
    super.key,
  });

  final List<PwSlotRow> slots;
  final Map<String, PwSlotState> states;
  final ValueChanged<PwSlotRow> onAssign;
  final ValueChanged<PwSlotRow> onPoints;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<Widget> children = [];
    String? group;
    for (final PwSlotRow s in slots) {
      final String g = '${shortDate(s.startsAt)} · ${nightWatchTitle(s.startsAt)}';
      if (g != group) {
        group = g;
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xs),
            child: Row(
              children: [
                Text(nightWatchTitle(s.startsAt), style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(width: AppSpacing.sm),
                Text(shortDate(s.startsAt), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        );
      }
      final PwSlotState? state = states[s.id];
      children.add(
        Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: scheme.outlineVariant))),
          child: Row(
            children: [
              SizedBox(width: 110, child: Text('${hhmm(s.startsAt)} to ${hhmm(s.endsAt)}', style: text.bodyMedium)),
              Expanded(
                child: Text(
                  s.member?.name ?? 'Not assigned',
                  style: text.bodyMedium?.copyWith(
                    color: s.member == null ? scheme.onSurfaceVariant : null,
                    fontWeight: s.member == null ? null : FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (state != null && state != PwSlotState.upcoming) ...[_StateChip(state), const SizedBox(width: AppSpacing.md)],
              TextButton(
                onPressed: () => onPoints(s),
                child: Text(s.points.isEmpty ? 'Add points' : '${s.points.length} points'),
              ),
              TextButton(onPressed: () => onAssign(s), child: Text(s.member == null ? 'Assign' : 'Change')),
            ],
          ),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip(this.state);
  final PwSlotState state;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final (Color bg, Color fg) = switch (state) {
      PwSlotState.live => (scheme.primaryContainer, scheme.onPrimaryContainer),
      PwSlotState.notStarted || PwSlotState.dropped => (scheme.errorContainer, scheme.onErrorContainer),
      _ => (scheme.surfaceContainerHigh, scheme.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(state.label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg)),
    );
  }
}

/// Search members by name and pick one (or clear the slot).
class MemberPicker extends StatefulWidget {
  const MemberPicker({required this.search, required this.onPick, this.canClear = false, super.key});

  final Future<List<PwMember>> Function(String query) search;
  final ValueChanged<PwMember?> onPick;
  final bool canClear;

  @override
  State<MemberPicker> createState() => _MemberPickerState();
}

class _MemberPickerState extends State<MemberPicker> {
  List<PwMember> _results = const [];
  int _seq = 0;

  Future<void> _run(String q) async {
    final int seq = ++_seq;
    final List<PwMember> r = await widget.search(q);
    if (mounted && seq == _seq) setState(() => _results = r);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('pw-member-search'),
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Search members by name', prefixIcon: Icon(Icons.search)),
          onChanged: _run,
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 280,
          child: _results.isEmpty
              ? const Center(child: Text('Type a name to find a member.'))
              : ListView(
                  children: [
                    for (final PwMember m in _results)
                      ListTile(title: Text(m.name), onTap: () => widget.onPick(m)),
                  ],
                ),
        ),
        if (widget.canClear)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(onPressed: () => widget.onPick(null), child: const Text('Leave this hour unassigned')),
          ),
      ],
    );
  }
}

/// One prayer point per line, up to 10.
class PointsEditor extends StatefulWidget {
  const PointsEditor({required this.initial, required this.onSave, super.key});
  final List<String> initial;
  final ValueChanged<List<String>> onSave;

  @override
  State<PointsEditor> createState() => _PointsEditorState();
}

class _PointsEditorState extends State<PointsEditor> {
  late final TextEditingController _c = TextEditingController(text: widget.initial.join('\n'));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _c,
          minLines: 5,
          maxLines: 10,
          decoration: const InputDecoration(labelText: 'Prayer points', helperText: 'One point per line, up to 10.'),
        ),
        const SizedBox(height: AppSpacing.lg),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(onPressed: () => widget.onSave(_c.text.split('\n')), child: const Text('Save points')),
        ),
      ],
    );
  }
}
