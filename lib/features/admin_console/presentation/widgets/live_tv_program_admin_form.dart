import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../church_hub/domain/entities/live_tv_program.dart';
import '../providers/live_tv_program_delete_view_model.dart';
import '../providers/live_tv_program_form_view_model.dart';

const List<String> _weekdayLabels = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
];

/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, the same screen/widget split every prior admin form used.
/// [LiveTvProgram.startTime]/[LiveTvProgram.endTime] are stored as raw
/// `HH:MM` 24-hour strings, same convention `ServiceTimeAdminForm` uses.
class LiveTvProgramAdminForm extends ConsumerStatefulWidget {
  const LiveTvProgramAdminForm({
    required this.onSaved,
    this.existingProgram,
    super.key,
  });

  final LiveTvProgram? existingProgram;
  final VoidCallback onSaved;

  @override
  ConsumerState<LiveTvProgramAdminForm> createState() =>
      _LiveTvProgramAdminFormState();
}

class _LiveTvProgramAdminFormState extends ConsumerState<LiveTvProgramAdminForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.existingProgram?.title ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.existingProgram?.description ?? '',
  );
  late final TextEditingController _startTime = TextEditingController(
    text: widget.existingProgram?.startTime.substring(0, 5) ?? '',
  );
  late final TextEditingController _endTime = TextEditingController(
    text: widget.existingProgram?.endTime?.substring(0, 5) ?? '',
  );
  late final TextEditingController _sortOrder = TextEditingController(
    text: (widget.existingProgram?.sortOrder ?? 0).toString(),
  );

  late int _dayOfWeek = widget.existingProgram?.dayOfWeek ?? 0;
  late bool _isLive = widget.existingProgram?.isLive ?? false;
  late bool _isActive = widget.existingProgram?.isActive ?? true;
  String? _errorText;

  static final RegExp _timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _startTime.dispose();
    _endTime.dispose();
    _sortOrder.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    final String startTime = _startTime.text.trim();
    final String endTime = _endTime.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Title is required.');
      return;
    }
    if (!_timePattern.hasMatch(startTime)) {
      setState(() => _errorText = 'Start time must be in HH:MM (24h) format.');
      return;
    }
    if (endTime.isNotEmpty && !_timePattern.hasMatch(endTime)) {
      setState(() => _errorText = 'End time must be in HH:MM (24h) format.');
      return;
    }
    setState(() => _errorText = null);

    final data = <String, dynamic>{
      'title': title,
      'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
      'day_of_week': _dayOfWeek,
      'start_time': '$startTime:00',
      'end_time': endTime.isEmpty ? null : '$endTime:00',
      'is_live': _isLive,
      'is_active': _isActive,
      'sort_order': int.tryParse(_sortOrder.text.trim()) ?? 0,
    };

    final notifier = ref.read(liveTvProgramFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingProgram?.id, data: data);

    if (!mounted) return;
    final state = ref.read(liveTvProgramFormViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      final String failureText = error is Failure
          ? failureMessage(error)
          : 'Something went wrong. Please try again.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failureText)));
      return;
    }
    widget.onSaved();
  }

  Future<void> _confirmDelete() async {
    final String? id = widget.existingProgram?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this program slot?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(liveTvProgramDeleteViewModelProvider(id).notifier).delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingProgram != null;
    final bool isSaving = ref.watch(
      liveTvProgramFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          liveTvProgramDeleteViewModelProvider(
            widget.existingProgram!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(label: 'Title', controller: _title),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Description (optional)',
          controller: _description,
          maxLines: 3,
        ),
        const SizedBox(height: AppSpacing.lg),
        DropdownButtonFormField<int>(
          initialValue: _dayOfWeek,
          decoration: const InputDecoration(labelText: 'Day of week'),
          items: [
            for (var day = 0; day < 7; day++)
              DropdownMenuItem(value: day, child: Text(_weekdayLabels[day])),
          ],
          onChanged: (value) => setState(() => _dayOfWeek = value!),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Start time (24h HH:MM)',
          controller: _startTime,
          hint: 'e.g. 09:00',
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'End time (optional, 24h HH:MM)',
          controller: _endTime,
          hint: 'e.g. 10:30',
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Sort Order',
          controller: _sortOrder,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppSpacing.lg),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Live broadcast slot'),
          subtitle: const Text(
            'On = this slot shows a LIVE badge and points members to the '
            'live view, rather than a scheduled program.',
          ),
          value: _isLive,
          onChanged: (value) => setState(() => _isLive = value),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Active'),
          value: _isActive,
          onChanged: (value) => setState(() => _isActive = value),
        ),
        if (_errorText != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            _errorText!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        PremiumButton(
          label: isEditing ? 'Save Changes' : 'Add',
          isLoading: isSaving,
          onPressed: isBusy ? null : _save,
        ),
        if (isEditing) ...[
          const SizedBox(height: AppSpacing.md),
          PremiumButton(
            label: 'Delete',
            variant: PremiumButtonVariant.tertiary,
            isLoading: isDeleting,
            onPressed: isBusy ? null : _confirmDelete,
          ),
        ],
      ],
    );
  }
}
