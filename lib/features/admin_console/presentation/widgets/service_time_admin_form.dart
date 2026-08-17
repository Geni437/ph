import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../church_hub/domain/entities/service_time.dart';
import '../providers/service_time_delete_view_model.dart';
import '../providers/service_time_form_view_model.dart';

const List<String> _weekdayLabels = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
];

/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, the same screen/widget split every prior admin form used.
/// [ServiceTime.startTime] is stored as a raw `HH:MM` 24-hour string
/// (matching the domain entity's own documented shape) rather than using
/// a dedicated time-picker widget, keeping this form consistent with
/// every other plain-text admin field.
class ServiceTimeAdminForm extends ConsumerStatefulWidget {
  const ServiceTimeAdminForm({
    required this.onSaved,
    this.existingServiceTime,
    super.key,
  });

  final ServiceTime? existingServiceTime;
  final VoidCallback onSaved;

  @override
  ConsumerState<ServiceTimeAdminForm> createState() =>
      _ServiceTimeAdminFormState();
}

class _ServiceTimeAdminFormState extends ConsumerState<ServiceTimeAdminForm> {
  late final TextEditingController _label = TextEditingController(
    text: widget.existingServiceTime?.label ?? '',
  );
  late final TextEditingController _startTime = TextEditingController(
    text: widget.existingServiceTime?.startTime.substring(0, 5) ?? '',
  );
  late final TextEditingController _location = TextEditingController(
    text: widget.existingServiceTime?.location ?? '',
  );
  late final TextEditingController _sortOrder = TextEditingController(
    text: (widget.existingServiceTime?.sortOrder ?? 0).toString(),
  );

  late int _dayOfWeek = widget.existingServiceTime?.dayOfWeek ?? 0;
  late bool _isActive = widget.existingServiceTime?.isActive ?? true;
  String? _errorText;

  @override
  void dispose() {
    _label.dispose();
    _startTime.dispose();
    _location.dispose();
    _sortOrder.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String label = _label.text.trim();
    final String startTime = _startTime.text.trim();
    if (label.isEmpty) {
      setState(() => _errorText = 'Label is required.');
      return;
    }
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(startTime)) {
      setState(() => _errorText = 'Start time must be in HH:MM (24h) format.');
      return;
    }
    setState(() => _errorText = null);

    final data = <String, dynamic>{
      'label': label,
      'day_of_week': _dayOfWeek,
      'start_time': '$startTime:00',
      'location': _location.text.trim().isEmpty ? null : _location.text.trim(),
      'is_active': _isActive,
      'sort_order': int.tryParse(_sortOrder.text.trim()) ?? 0,
    };

    final notifier = ref.read(serviceTimeFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingServiceTime?.id, data: data);

    if (!mounted) return;
    final state = ref.read(serviceTimeFormViewModelProvider);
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
    final String? id = widget.existingServiceTime?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this service time?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(serviceTimeDeleteViewModelProvider(id).notifier).delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingServiceTime != null;
    final bool isSaving = ref.watch(
      serviceTimeFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          serviceTimeDeleteViewModelProvider(
            widget.existingServiceTime!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(label: 'Label', controller: _label),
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
        PremiumTextField(label: 'Location (optional)', controller: _location),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Sort Order',
          controller: _sortOrder,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppSpacing.lg),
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
