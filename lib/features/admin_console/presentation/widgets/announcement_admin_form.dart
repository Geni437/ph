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
import '../../../church_hub/domain/entities/announcement.dart';
import '../providers/announcement_delete_view_model.dart';
import '../providers/announcement_form_view_model.dart';

/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, the same screen/widget split every prior admin form used.
class AnnouncementAdminForm extends ConsumerStatefulWidget {
  const AnnouncementAdminForm({
    required this.onSaved,
    this.existingAnnouncement,
    super.key,
  });

  final Announcement? existingAnnouncement;
  final VoidCallback onSaved;

  @override
  ConsumerState<AnnouncementAdminForm> createState() =>
      _AnnouncementAdminFormState();
}

class _AnnouncementAdminFormState
    extends ConsumerState<AnnouncementAdminForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.existingAnnouncement?.title ?? '',
  );
  late final TextEditingController _body = TextEditingController(
    text: widget.existingAnnouncement?.body ?? '',
  );
  late final TextEditingController _imageUrl = TextEditingController(
    text: widget.existingAnnouncement?.imageUrl ?? '',
  );

  late bool _isPinned = widget.existingAnnouncement?.isPinned ?? false;
  late DateTime _publishedAt =
      widget.existingAnnouncement?.publishedAt ?? DateTime.now();
  late DateTime? _expiresAt = widget.existingAnnouncement?.expiresAt;
  String? _errorText;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    final String body = _body.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Title is required.');
      return;
    }
    if (body.isEmpty) {
      setState(() => _errorText = 'Body is required.');
      return;
    }
    if (_expiresAt != null && _expiresAt!.isBefore(_publishedAt)) {
      setState(
        () => _errorText = 'Expiry must be after the publish date.',
      );
      return;
    }
    setState(() => _errorText = null);

    final data = <String, dynamic>{
      'title': title,
      'body': body,
      'is_pinned': _isPinned,
      'published_at': _publishedAt.toIso8601String(),
      'expires_at': _expiresAt?.toIso8601String(),
      'image_url': _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim(),
    };

    final notifier = ref.read(announcementFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingAnnouncement?.id, data: data);

    if (!mounted) return;
    final state = ref.read(announcementFormViewModelProvider);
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
    final String? id = widget.existingAnnouncement?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this announcement?',
      message: 'This removes it from the app for every member. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(announcementDeleteViewModelProvider(id).notifier).delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingAnnouncement != null;
    final bool isSaving = ref.watch(
      announcementFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          announcementDeleteViewModelProvider(
            widget.existingAnnouncement!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(label: 'Title', controller: _title),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(label: 'Body', controller: _body, maxLines: 4),
        const SizedBox(height: AppSpacing.lg),
        PremiumImagePickerField(
          label: 'Image (optional)',
          controller: _imageUrl,
          storageFolder: 'announcements',
        ),
        const SizedBox(height: AppSpacing.lg),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Pin to the top of the dashboard'),
          value: _isPinned,
          onChanged: (value) => setState(() => _isPinned = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumDateTimeField(
          label: 'Published at',
          value: _publishedAt,
          onChanged: (value) => setState(() => _publishedAt = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumDateTimeField(
          label: 'Expires at (optional)',
          value: _expiresAt,
          onChanged: (value) => setState(() => _expiresAt = value),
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
