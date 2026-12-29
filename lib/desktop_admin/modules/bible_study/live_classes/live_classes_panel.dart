import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../features/bible_study/domain/entities/bible_study_lesson.dart';
import '../../../widgets/admin_form_dialog.dart';
import '../../../widgets/admin_status_chip.dart';
import 'live_class.dart';
import 'live_classes_providers.dart';

const List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String _two(int n) => n.toString().padLeft(2, '0');

/// "Wed 30 Dec, 19:00" in this PC's time.
String classTimeLabel(DateTime t) {
  final DateTime l = t.toLocal();
  return '${_weekdays[l.weekday - 1]} ${l.day} ${_months[l.month - 1]}, ${_two(l.hour)}:${_two(l.minute)}';
}

(String, ChipTone) _status(AdminClassStatus s) => switch (s) {
      AdminClassStatus.scheduled => ('Scheduled', ChipTone.accent),
      AdminClassStatus.live => ('Live now', ChipTone.live),
      AdminClassStatus.ended => ('Ended', ChipTone.neutral),
      AdminClassStatus.cancelled => ('Cancelled', ChipTone.bad),
    };

/// The Live classes tab of a course: classes the teacher runs from this app
/// for one day each, which members join in Prayer Watch.
class LiveClassesPanel extends ConsumerWidget {
  const LiveClassesPanel({required this.courseId, required this.days, required this.onOpenClassroom, super.key});

  final String courseId;
  final List<BibleStudyLesson> days;
  final void Function(AdminLiveClass liveClass) onOpenClassroom;

  String _dayLabel(String lessonId) {
    final int i = days.indexWhere((d) => d.id == lessonId);
    return i == -1 ? 'A day' : 'Day ${i + 1}';
  }

  Future<void> _edit(BuildContext context, {AdminLiveClass? existing}) {
    return showAdminFormDialog(
      context: context,
      title: existing == null ? 'Schedule a live class' : 'Edit live class',
      child: _ClassForm(courseId: courseId, days: days, existing: existing),
    );
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref, AdminLiveClass c) async {
    final bool ok = await showAdminConfirmDialog(
      context,
      title: 'Cancel this class?',
      message: '"${c.title}" will no longer show in Prayer Watch, and members won\'t get its reminder.',
      confirmLabel: 'Cancel class',
      cancelLabel: 'Keep it',
      isDestructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(liveClassesRepositoryProvider).cancel(c.id);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(const SnackBar(content: Text("Couldn't cancel the class. Check the connection and try again.")));
      }
    }
    ref.invalidate(courseLiveClassesProvider(courseId));
  }

  Widget _scheduleButton(BuildContext context) => FilledButton.icon(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Schedule class'),
        onPressed: days.isEmpty ? null : () => unawaited(_edit(context)),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ref.watch(courseLiveClassesProvider(courseId)).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Couldn't load the live classes."),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () => ref.invalidate(courseLiveClassesProvider(courseId)),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
          data: (items) {
            if (items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('No live classes yet', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      days.isEmpty
                          ? 'Add a day to this course first. Each class belongs to one day.'
                          : 'Schedule a class for a day of this course. Members join it in the Prayer Watch app.',
                      style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _scheduleButton(context),
                  ],
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('${items.length} ${items.length == 1 ? 'class' : 'classes'}', style: text.bodyMedium),
                    const Spacer(),
                    _scheduleButton(context),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final AdminLiveClass c = items[i];
                      final (String label, ChipTone tone) = _status(c.status);
                      final bool open = c.status == AdminClassStatus.scheduled || c.status == AdminClassStatus.live;
                      return ListTile(
                        leading: Icon(c.status == AdminClassStatus.live ? Icons.sensors : Icons.videocam_outlined),
                        title: Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text('${_dayLabel(c.lessonId)} · ${classTimeLabel(c.startsAt)} · ${c.minutes} min'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            StatusChip(label, tone: tone),
                            const SizedBox(width: AppSpacing.md),
                            if (open)
                              FilledButton.tonal(
                                onPressed: () => onOpenClassroom(c),
                                child: const Text('Open classroom'),
                              ),
                            if (c.status == AdminClassStatus.scheduled) ...[
                              IconButton(
                                tooltip: 'Edit ${c.title}',
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () => unawaited(_edit(context, existing: c)),
                              ),
                              IconButton(
                                tooltip: 'Cancel ${c.title}',
                                icon: Icon(Icons.event_busy_outlined, size: 18, color: scheme.error),
                                onPressed: () => _cancel(context, ref, c),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
  }
}

class _ClassForm extends ConsumerStatefulWidget {
  const _ClassForm({required this.courseId, required this.days, this.existing});

  final String courseId;
  final List<BibleStudyLesson> days;
  final AdminLiveClass? existing;

  @override
  ConsumerState<_ClassForm> createState() => _ClassFormState();
}

class _ClassFormState extends ConsumerState<_ClassForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.existing?.title ?? '');
  late final TextEditingController _minutes = TextEditingController(text: '${widget.existing?.minutes ?? 60}');
  late String? _lessonId = widget.existing?.lessonId;
  late DateTime _start = widget.existing?.startsAt.toLocal() ?? _nextHour();
  String? _saveError;
  bool _saving = false;

  static DateTime _nextHour() {
    final DateTime n = DateTime.now().add(const Duration(hours: 1));
    return DateTime(n.year, n.month, n.day, n.hour);
  }

  @override
  void dispose() {
    _title.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? d = await showDatePicker(
      context: context,
      initialDate: _start.isBefore(now) ? now : _start,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 366)),
    );
    if (d != null) setState(() => _start = DateTime(d.year, d.month, d.day, _start.hour, _start.minute));
  }

  Future<void> _pickTime() async {
    final TimeOfDay? t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_start));
    if (t != null) setState(() => _start = DateTime(_start.year, _start.month, _start.day, t.hour, t.minute));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_start.isBefore(DateTime.now())) {
      setState(() => _saveError = 'Pick a start time that is still to come.');
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final repo = ref.read(liveClassesRepositoryProvider);
    final int minutes = int.parse(_minutes.text.trim());
    try {
      final AdminLiveClass? e = widget.existing;
      if (e == null) {
        await repo.create(
          courseId: widget.courseId, lessonId: _lessonId!, title: _title.text, startsAt: _start, minutes: minutes,
        );
      } else {
        await repo.update(e.id, lessonId: _lessonId!, title: _title.text, startsAt: _start, minutes: minutes);
      }
      ref.invalidate(courseLiveClassesProvider(widget.courseId));
      if (mounted) Navigator.of(context).pop();
    } on Object {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveError = "Couldn't save this class. Check the connection and try again.";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String date = classTimeLabel(_start).split(',').first;
    final String time = '${_two(_start.hour)}:${_two(_start.minute)}';
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _lessonId,
            decoration: const InputDecoration(labelText: 'Day'),
            items: [
              for (int i = 0; i < widget.days.length; i++)
                DropdownMenuItem<String>(
                  value: widget.days[i].id,
                  child: Text('Day ${i + 1}: ${widget.days[i].title}', overflow: TextOverflow.ellipsis),
                ),
            ],
            validator: (v) => v == null ? 'Choose the day' : null,
            onChanged: (v) => setState(() => _lessonId = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _title,
            maxLength: 150,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Give the class a title' : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(date),
                  onPressed: _saving ? null : _pickDate,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.schedule, size: 18),
                  label: Text(time),
                  onPressed: _saving ? null : _pickTime,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 120,
                child: TextFormField(
                  controller: _minutes,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Minutes'),
                  validator: (v) {
                    final int? m = int.tryParse((v ?? '').trim());
                    return (m == null || m < 5 || m > 480) ? 'Between 5 and 480 minutes' : null;
                  },
                ),
              ),
            ],
          ),
          if (_saveError != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(_saveError!, style: TextStyle(color: scheme.error)),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: _saving ? null : () => Navigator.of(context).pop(), child: const Text('Cancel')),
              const SizedBox(width: AppSpacing.sm),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
