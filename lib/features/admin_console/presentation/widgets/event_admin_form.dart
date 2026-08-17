import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_date_time_field.dart';
import '../../../../core/widgets/premium_image_picker_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../events/domain/entities/event.dart';
import '../providers/admin_events_provider.dart';
import '../providers/event_delete_view_model.dart';
import '../providers/event_form_view_model.dart';

/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, the same screen/widget split every prior admin form used.
class EventAdminForm extends ConsumerStatefulWidget {
  const EventAdminForm({required this.onSaved, this.existingEvent, super.key});

  final Event? existingEvent;
  final VoidCallback onSaved;

  @override
  ConsumerState<EventAdminForm> createState() => _EventAdminFormState();
}

class _EventAdminFormState extends ConsumerState<EventAdminForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.existingEvent?.title ?? '',
  );
  late final TextEditingController _location = TextEditingController(
    text: widget.existingEvent?.location ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.existingEvent?.description ?? '',
  );
  late final TextEditingController _imageUrl = TextEditingController(
    text: widget.existingEvent?.imageUrl ?? '',
  );

  late String? _categoryId = widget.existingEvent?.categoryId;
  late DateTime? _startsAt = widget.existingEvent?.startsAt;
  late DateTime? _endsAt = widget.existingEvent?.endsAt;
  String? _errorText;

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _description.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    final DateTime? startsAt = _startsAt;
    if (title.isEmpty) {
      setState(() => _errorText = 'Title is required.');
      return;
    }
    if (startsAt == null) {
      setState(() => _errorText = 'Start date & time is required.');
      return;
    }
    if (_endsAt != null && _endsAt!.isBefore(startsAt)) {
      setState(() => _errorText = 'End time must be after the start time.');
      return;
    }
    setState(() => _errorText = null);

    final data = <String, dynamic>{
      'title': title,
      'starts_at': startsAt.toIso8601String(),
      'ends_at': _endsAt?.toIso8601String(),
      'location': _location.text.trim().isEmpty ? null : _location.text.trim(),
      'description': _description.text.trim().isEmpty
          ? null
          : _description.text.trim(),
      'image_url': _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim(),
      'category_id': _categoryId,
    };

    final notifier = ref.read(eventFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingEvent?.id, data: data);

    if (!mounted) return;
    final state = ref.read(eventFormViewModelProvider);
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
    final String? id = widget.existingEvent?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this event?',
      message:
          'This removes it from the app, including any RSVPs. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(eventDeleteViewModelProvider(id).notifier).delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingEvent != null;
    final bool isSaving = ref.watch(
      eventFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          eventDeleteViewModelProvider(
            widget.existingEvent!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;
    final asyncCategories = ref.watch(adminEventCategoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(label: 'Title', controller: _title),
        const SizedBox(height: AppSpacing.lg),
        PremiumDateTimeField(
          label: 'Starts at',
          value: _startsAt,
          onChanged: (value) => setState(() => _startsAt = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumDateTimeField(
          label: 'Ends at (optional)',
          value: _endsAt,
          onChanged: (value) => setState(() => _endsAt = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(label: 'Location (optional)', controller: _location),
        const SizedBox(height: AppSpacing.lg),
        asyncCategories.when(
          data: (categories) => DropdownButtonFormField<String?>(
            initialValue: _categoryId,
            decoration: const InputDecoration(labelText: 'Category (optional)'),
            items: [
              const DropdownMenuItem(child: Text('None')),
              ...categories.map(
                (category) => DropdownMenuItem<String?>(
                  value: category.id,
                  child: Text(category.name),
                ),
              ),
            ],
            onChanged: (value) => setState(() => _categoryId = value),
          ),
          loading: () => const LinearProgressIndicator(),
          error: (error, stackTrace) =>
              const Text('Could not load categories.'),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumImagePickerField(
          label: 'Image',
          controller: _imageUrl,
          storageFolder: 'events',
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Description (optional)',
          controller: _description,
          maxLines: 4,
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
          label: isEditing ? 'Save Changes' : 'Publish',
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
