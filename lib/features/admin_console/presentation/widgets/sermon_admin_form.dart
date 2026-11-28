import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_date_time_field.dart';
import '../../../../core/widgets/premium_image_picker_field.dart';
import '../../../../core/widgets/premium_media_upload_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../../core/widgets/premium_youtube_field.dart';
import '../../../live_church/domain/entities/sermon.dart';
import '../providers/admin_sermons_provider.dart';
import '../providers/sermon_delete_view_model.dart';
import '../providers/sermon_form_view_model.dart';

/// A sermon and a "podcast" are the same row — whichever of [Sermon]'s
/// `videoUrl`/`audioUrl` is set decides which mode the member app treats
/// it as (see `SermonX.hasAudio`/`hasVideo`), so this one form covers
/// both rather than needing a separate podcast authoring screen.
/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, the same screen/widget split every prior admin form used.
class SermonAdminForm extends ConsumerStatefulWidget {
  const SermonAdminForm({
    required this.onSaved,
    this.existingSermon,
    super.key,
  });

  final Sermon? existingSermon;
  final VoidCallback onSaved;

  @override
  ConsumerState<SermonAdminForm> createState() => _SermonAdminFormState();
}

class _SermonAdminFormState extends ConsumerState<SermonAdminForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.existingSermon?.title ?? '',
  );
  late final TextEditingController _speaker = TextEditingController(
    text: widget.existingSermon?.speaker ?? '',
  );
  late final TextEditingController _series = TextEditingController(
    text: widget.existingSermon?.series ?? '',
  );
  late final TextEditingController _thumbnailUrl = TextEditingController(
    text: widget.existingSermon?.thumbnailUrl ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.existingSermon?.description ?? '',
  );
  late final TextEditingController _videoUrl = TextEditingController(
    text: widget.existingSermon?.videoUrl ?? '',
  );
  late final TextEditingController _hostedVideoUrl = TextEditingController(
    text: widget.existingSermon?.hostedVideoUrl ?? '',
  );
  late final TextEditingController _audioUrl = TextEditingController(
    text: widget.existingSermon?.audioUrl ?? '',
  );
  late final TextEditingController _durationMinutes = TextEditingController(
    text: widget.existingSermon?.durationSeconds == null
        ? ''
        : (widget.existingSermon!.durationSeconds! / 60).round().toString(),
  );

  late String? _categoryId = widget.existingSermon?.categoryId;
  late bool _isFeatured = widget.existingSermon?.isFeatured ?? false;
  late DateTime _publishedAt =
      widget.existingSermon?.publishedAt ?? DateTime.now();
  String? _errorText;

  @override
  void dispose() {
    _title.dispose();
    _speaker.dispose();
    _series.dispose();
    _thumbnailUrl.dispose();
    _description.dispose();
    _videoUrl.dispose();
    _hostedVideoUrl.dispose();
    _audioUrl.dispose();
    _durationMinutes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Title is required.');
      return;
    }
    final String videoUrl = _videoUrl.text.trim();
    final String hostedVideoUrl = _hostedVideoUrl.text.trim();
    final String audioUrl = _audioUrl.text.trim();
    if (videoUrl.isEmpty && hostedVideoUrl.isEmpty && audioUrl.isEmpty) {
      setState(
        () => _errorText = 'Add a video URL, an audio URL, or both.',
      );
      return;
    }
    setState(() => _errorText = null);

    final int? durationMinutes = int.tryParse(_durationMinutes.text.trim());

    final data = <String, dynamic>{
      'title': title,
      'speaker': _speaker.text.trim().isEmpty ? null : _speaker.text.trim(),
      'series': _series.text.trim().isEmpty ? null : _series.text.trim(),
      'category_id': _categoryId,
      'thumbnail_url': _thumbnailUrl.text.trim().isEmpty
          ? null
          : _thumbnailUrl.text.trim(),
      'description': _description.text.trim().isEmpty
          ? null
          : _description.text.trim(),
      'video_url': videoUrl.isEmpty ? null : videoUrl,
      'hosted_video_url': hostedVideoUrl.isEmpty ? null : hostedVideoUrl,
      'audio_url': audioUrl.isEmpty ? null : audioUrl,
      'duration_seconds': durationMinutes == null
          ? null
          : durationMinutes * 60,
      'is_featured': _isFeatured,
      'published_at': _publishedAt.toIso8601String(),
    };

    final notifier = ref.read(sermonFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingSermon?.id, data: data);

    if (!mounted) return;
    final state = ref.read(sermonFormViewModelProvider);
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
    final String? id = widget.existingSermon?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this sermon?',
      message:
          'This removes it from the app for every member. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(sermonDeleteViewModelProvider(id).notifier).delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingSermon != null;
    final bool isSaving = ref.watch(
      sermonFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          sermonDeleteViewModelProvider(
            widget.existingSermon!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;
    final asyncCategories = ref.watch(adminSermonCategoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(label: 'Title', controller: _title),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Speaker (optional)',
          controller: _speaker,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(label: 'Series (optional)', controller: _series),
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
          label: 'Thumbnail',
          controller: _thumbnailUrl,
          storageFolder: 'sermons',
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Description (optional)',
          controller: _description,
          maxLines: 4,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumYoutubeField(label: 'Video URL (optional)', controller: _videoUrl),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label:
              'Self-hosted video URL (optional) — takes priority over the YouTube URL above',
          controller: _hostedVideoUrl,
          hint: 'https://...',
          keyboardType: TextInputType.url,
          prefixIcon: Icons.cloud_outlined,
        ),
        const SizedBox(height: AppSpacing.sm),
        PremiumMediaUploadField(
          label: 'Or upload the video/audio file directly',
          controller: _hostedVideoUrl,
          titleForUpload: () => _title.text,
          category: _categoryId,
          contentType: 'sermon',
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Audio URL (optional) — makes this a podcast episode',
          controller: _audioUrl,
          hint: 'https://...',
          keyboardType: TextInputType.url,
          prefixIcon: Icons.headphones_outlined,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Duration in minutes (optional)',
          controller: _durationMinutes,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppSpacing.lg),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Featured on the home dashboard'),
          value: _isFeatured,
          onChanged: (value) => setState(() => _isFeatured = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumDateTimeField(
          label: 'Published at',
          value: _publishedAt,
          onChanged: (value) => setState(() => _publishedAt = value),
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
