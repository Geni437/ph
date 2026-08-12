import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../domain/entities/dream_entry.dart';
import '../../domain/entities/dream_mood.dart';
import '../../domain/entities/dream_tag.dart';
import '../providers/delete_entry_view_model.dart';
import '../providers/dream_entry_form_view_model.dart';
import '../providers/dream_tags_provider.dart';

/// Backs both creating a new entry and editing an existing one — pass
/// [existingEntry] to prefill and reveal the Delete action. Self-
/// contained, the same "owns its own field state and submit handling"
/// pattern `PrayerRequestForm`/`PrayerWallPostForm` established.
class DreamEntryForm extends ConsumerStatefulWidget {
  const DreamEntryForm({required this.onSaved, this.existingEntry, super.key});

  final DreamEntry? existingEntry;
  final VoidCallback onSaved;

  @override
  ConsumerState<DreamEntryForm> createState() => _DreamEntryFormState();
}

class _DreamEntryFormState extends ConsumerState<DreamEntryForm> {
  late final TextEditingController _titleController = TextEditingController(
    text: widget.existingEntry?.title ?? '',
  );
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.existingEntry?.description ?? '');
  late final TextEditingController _notesController = TextEditingController(
    text: widget.existingEntry?.interpretationNotes ?? '',
  );
  late DateTime _dreamDate = widget.existingEntry?.dreamDate ?? DateTime.now();
  late DreamMood? _mood = widget.existingEntry?.mood;
  late String? _tagId = widget.existingEntry?.tagId;
  late bool _isShared = widget.existingEntry?.isShared ?? false;
  String? _errorText;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dreamDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _dreamDate = picked);
  }

  Future<void> _save() async {
    final String description = _descriptionController.text.trim();
    if (description.isEmpty) {
      setState(() => _errorText = 'Please describe your dream.');
      return;
    }
    setState(() => _errorText = null);

    final String title = _titleController.text.trim();
    final String notes = _notesController.text.trim();
    final notifier = ref.read(dreamEntryFormViewModelProvider.notifier);
    await notifier.save(
      id: widget.existingEntry?.id,
      title: title.isEmpty ? null : title,
      description: description,
      dreamDate: _dreamDate,
      mood: _mood,
      interpretationNotes: notes.isEmpty ? null : notes,
      tagId: _tagId,
      isShared: _isShared,
    );

    if (!mounted) return;
    final state = ref.read(dreamEntryFormViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      final String failureText = error is Failure
          ? failureMessage(error)
          : 'Something went wrong. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureText)),
      );
      return;
    }

    widget.onSaved();
  }

  Future<void> _confirmDelete() async {
    final DreamEntry? entry = widget.existingEntry;
    if (entry == null) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this entry?'),
        content: const Text('This permanently removes this dream entry.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(deleteEntryViewModelProvider(entry.id).notifier).delete();
      if (!mounted) return;
      widget.onSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<DreamTag> tags = ref.watch(dreamTagsProvider).value ?? const [];
    final bool isSaving = ref.watch(
      dreamEntryFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting = widget.existingEntry != null &&
        ref.watch(
          deleteEntryViewModelProvider(
            widget.existingEntry!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(
          label: 'Title (optional)',
          controller: _titleController,
          enabled: !isBusy,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Describe your dream',
          hint: 'What happened in the dream...',
          controller: _descriptionController,
          maxLines: 5,
          errorText: _errorText,
          enabled: !isBusy,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Date', style: textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton(
          onPressed: isBusy ? null : _pickDate,
          child: Text(formatShortDate(_dreamDate)),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Mood (optional)', style: textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: DreamMood.values.map((mood) {
            return ChoiceChip(
              label: Text(mood.label),
              selected: _mood == mood,
              onSelected: isBusy
                  ? null
                  : (selected) =>
                      setState(() => _mood = selected ? mood : null),
            );
          }).toList(),
        ),
        if (tags.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Tag (optional)', style: textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: tags.map((tag) {
              return ChoiceChip(
                label: Text(tag.name),
                selected: _tagId == tag.id,
                onSelected: isBusy
                    ? null
                    : (selected) =>
                        setState(() => _tagId = selected ? tag.id : null),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Your interpretation notes (optional)',
          hint: 'What do you think this dream might mean...',
          controller: _notesController,
          maxLines: 3,
          enabled: !isBusy,
        ),
        const SizedBox(height: AppSpacing.lg),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Share for interpretation help', style: textTheme.titleSmall),
          subtitle: const Text('Visible to admins, who may reply.'),
          value: _isShared,
          onChanged: isBusy
              ? null
              : (value) => setState(() => _isShared = value),
        ),
        const SizedBox(height: AppSpacing.xxl),
        PremiumButton(
          label: widget.existingEntry == null ? 'Save Entry' : 'Save Changes',
          isLoading: isSaving,
          onPressed: isBusy ? null : _save,
        ),
        if (widget.existingEntry != null) ...[
          const SizedBox(height: AppSpacing.md),
          PremiumButton(
            label: 'Delete Entry',
            variant: PremiumButtonVariant.tertiary,
            isLoading: isDeleting,
            onPressed: isBusy ? null : _confirmDelete,
          ),
        ],
      ],
    );
  }
}
