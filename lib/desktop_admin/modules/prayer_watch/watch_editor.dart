import 'package:flutter/material.dart';

import '../../../core/theming/app_spacing.dart';
import '../dashboard/dashboard_desktop_screen.dart' show hhmm, shortDate;
import 'prayer_watch_repository.dart';

/// The next Friday 18:00 to Sunday 06:00: the usual weekend watch.
({DateTime start, DateTime end}) defaultWeekend(DateTime now) {
  int add = (DateTime.friday - now.weekday) % 7;
  if (add == 0 && now.hour >= 18) add = 7;
  final DateTime start = DateTime(now.year, now.month, now.day + add, 18);
  return (start: start, end: DateTime(start.year, start.month, start.day + 2, 6));
}

/// New / edit watch form. Calls [onSave] with the draft; the caller saves it.
class WatchEditor extends StatefulWidget {
  const WatchEditor({required this.onSave, this.existing, super.key});

  final PwWatchRow? existing;
  final Future<void> Function(PwWatchDraft draft) onSave;

  @override
  State<WatchEditor> createState() => _WatchEditorState();
}

class _WatchEditorState extends State<WatchEditor> {
  late final TextEditingController _title = TextEditingController(text: widget.existing?.title ?? 'Weekend Watch');
  late final TextEditingController _focus = TextEditingController(text: widget.existing?.focus ?? '');
  late DateTime _start;
  late DateTime _end;
  late int _minutes = widget.existing?.slotMinutes ?? 60;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ({DateTime start, DateTime end}) d = defaultWeekend(DateTime.now());
    _start = widget.existing?.startsAt ?? d.start;
    _end = widget.existing?.endsAt ?? d.end;
  }

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime initial) async {
    final DateTime? day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (day == null || !mounted) return null;
    final TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial));
    if (time == null) return null;
    return DateTime(day.year, day.month, day.day, time.hour, time.minute);
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    if (title.isEmpty) return setState(() => _error = 'Give the watch a title.');
    if (!_end.isAfter(_start)) return setState(() => _error = 'The watch must end after it starts.');
    if (_end.difference(_start) > const Duration(days: 7)) return setState(() => _error = 'A watch can last at most 7 days.');
    if (_start.minute % _minutes != 0) return setState(() => _error = 'Start on the hour or half hour.');
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await widget.onSave(
        PwWatchDraft(
          id: widget.existing?.id,
          title: title,
          focus: _focus.text,
          startsAt: _start,
          endsAt: _end,
          slotMinutes: _minutes,
        ),
      );
    } on Object catch (e) {
      if (mounted) setState(() => _error = 'Could not save the watch: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final int slots = _end.isAfter(_start) ? _end.difference(_start).inMinutes ~/ _minutes : 0;
    Widget when(String label, DateTime value, ValueChanged<DateTime> set) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton(
            onPressed: () async {
              final DateTime? picked = await _pick(value);
              if (picked != null) setState(() => set(picked));
            },
            child: Text('${shortDate(value)} · ${hhmm(value)}'),
          ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('pw-title'),
          controller: _title,
          decoration: const InputDecoration(labelText: 'Title'),
          maxLength: 80,
        ),
        TextField(
          controller: _focus,
          decoration: const InputDecoration(labelText: 'Prayer focus', hintText: 'For example: the families of our city'),
          maxLength: 200,
        ),
        const SizedBox(height: AppSpacing.md),
        Row(children: [when('Starts', _start, (v) => _start = v), const SizedBox(width: AppSpacing.md), when('Ends', _end, (v) => _end = v)]),
        const SizedBox(height: AppSpacing.lg),
        Text('Each person prays for', style: text.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 60, label: Text('1 hour')),
            ButtonSegment(value: 30, label: Text('30 minutes')),
          ],
          selected: {_minutes},
          onSelectionChanged: (s) => setState(() => _minutes = s.first),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('$slots prayer slots', style: text.bodyMedium),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(_error!, style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
        ],
        const SizedBox(height: AppSpacing.lg),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(onPressed: _saving ? null : _save, child: const Text('Save watch')),
        ),
      ],
    );
  }
}
