import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/failure_message.dart';
import '../../../core/error/result.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/premium_image_picker_field.dart';
import '../../../features/auth/presentation/providers/current_user_id_provider.dart';
import '../../../features/testimonies/data/repositories/testimonies_repository_impl.dart';
import '../../../features/testimonies/domain/entities/testimony.dart';
import '../../widgets/admin_field.dart';

/// Post or edit a testimony. A refused save stays open with the reason.
class TestimonyAdminForm extends ConsumerStatefulWidget {
  const TestimonyAdminForm({required this.onSaved, this.existing, super.key});

  final Testimony? existing;
  final VoidCallback onSaved;

  @override
  ConsumerState<TestimonyAdminForm> createState() => _TestimonyAdminFormState();
}

class _TestimonyAdminFormState extends ConsumerState<TestimonyAdminForm> {
  late final Testimony? _t = widget.existing;
  late final TextEditingController _title = TextEditingController(text: _t?.title ?? '');
  late final TextEditingController _story = TextEditingController(text: _t?.story ?? '');
  late final TextEditingController _picture = TextEditingController(text: _t?.imageUrl ?? '');
  late bool _published = _t?.isPublished ?? false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _story.dispose();
    _picture.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    String? author;
    try {
      author = ref.read(currentUserIdProvider);
    } on Object {
      author = null; // session ended: the post is saved without an author
    }
    final Result<void> result = await ref
        .read(testimoniesRepositoryProvider)
        .save(
          TestimonyDraft(
            id: _t?.id,
            title: _title.text,
            story: _story.text,
            imageUrl: _picture.text,
            isPublished: _published,
          ),
          authorId: author,
        );
    if (!mounted) return;
    final Failure? failure = result.failureOrNull;
    setState(() {
      _saving = false;
      _error = failure == null ? null : failureMessage(failure);
    });
    if (failure == null) widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    const SizedBox gap = SizedBox(height: AppSpacing.lg);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AdminField(label: 'Title', controller: _title, hint: '11 years of stomach pain, healed'),
        gap,
        AdminField(
          label: 'Testimony',
          controller: _story,
          maxLines: 8,
          helper: 'In the words of the person who shared it, up to $maxTestimonyStory characters.',
        ),
        gap,
        PremiumImagePickerField(label: 'Picture', controller: _picture, storageFolder: 'testimonies', height: 112),
        const SizedBox(height: AppSpacing.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Published'),
          subtitle: const Text('Members see it in the app.'),
          value: _published,
          onChanged: (v) => setState(() => _published = v),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(_error!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.error)),
        ],
        const SizedBox(height: AppSpacing.lg),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save testimony')),
        ),
      ],
    );
  }
}
