import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_toast.dart';
import '../../../../features/bible_study/domain/entities/bible_study_lesson.dart';
import '../../../../features/live_church/data/datasources/media_upload.dart';
import '../../../../features/live_church/presentation/providers/media_server_provider.dart';
import '../../../widgets/admin_form_dialog.dart';
import '../../../widgets/media_item_actions.dart';
import 'add_media_resource.dart';
import 'bible_study_resource.dart';
import 'resources_providers.dart';
import 'resources_repository.dart';

const XTypeGroup _pdfFiles = XTypeGroup(label: 'PDF', extensions: ['pdf']);
const XTypeGroup _audioFiles = XTypeGroup(label: 'audio', extensions: ['mp3', 'm4a', 'wav', 'aac', 'ogg', 'flac']);
const XTypeGroup _videoFiles = XTypeGroup(label: 'video', extensions: ['mp4', 'mov', 'm4v', 'mkv', 'webm']);

String _kindLabel(ResourceKind k) => switch (k) {
      ResourceKind.pdf => 'PDF',
      ResourceKind.audio => 'Audio',
      ResourceKind.video => 'Video',
      ResourceKind.link => 'Link',
    };

IconData _kindIcon(ResourceKind k) => switch (k) {
      ResourceKind.pdf => Icons.picture_as_pdf_outlined,
      ResourceKind.audio => Icons.headphones_outlined,
      ResourceKind.video => Icons.movie_outlined,
      ResourceKind.link => Icons.link,
    };

/// The Resources tab of a course: PDFs, audio, video and links that the
/// Prayer Watch app's Academy shows on the course page or on one day.
class ResourcesPanel extends ConsumerWidget {
  const ResourcesPanel({required this.courseId, required this.days, super.key});

  final String courseId;

  /// The course's days in order, for "Day N" labels and the "Belongs to" choice.
  final List<BibleStudyLesson> days;

  String _belongsTo(BibleStudyResource r) {
    if (r.lessonId == null) return 'Whole course';
    final int i = days.indexWhere((d) => d.id == r.lessonId);
    return i == -1 ? 'A day' : 'Day ${i + 1}';
  }

  Future<void> _add(BuildContext context, WidgetRef ref, ResourceKind kind, List<BibleStudyResource> current) {
    final int nextOrder = current.isEmpty ? 0 : current.map((r) => r.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
    return showAdminFormDialog(
      context: context,
      title: 'Add ${_kindLabel(kind).toLowerCase()}',
      child: _ResourceForm(
        courseId: courseId,
        kind: kind,
        days: days,
        sortOrder: nextOrder,
        onBackgroundUpload: (title, upload) => _watchUpload(context, ref, title, upload),
      ),
    );
  }

  void _watchUpload(BuildContext context, WidgetRef ref, String title, Future<void> upload) {
    showPremiumToast(context, 'Uploading "$title". Members see it once the upload finishes.');
    unawaited(upload.then(
      (_) {
        if (context.mounted) showPremiumToast(context, 'Uploaded "$title"');
      },
      onError: (Object e) {
        if (!context.mounted) return;
        // A failed upload removed its row; a paused one stays to resume.
        if (e is! MediaUploadPaused) ref.invalidate(courseResourcesProvider(courseId));
        showPremiumToast(context, '"$title": ${mediaErrorMessage(e)}');
      },
    ));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, BibleStudyResource r) async {
    final bool ok = await showAdminConfirmDialog(
      context,
      title: 'Delete this resource?',
      message: '"${r.title}" will be removed from the course and its file deleted. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!ok) return;
    await ref.read(resourcesRepositoryProvider).delete(r);
    ref.invalidate(courseResourcesProvider(courseId));
  }

  Future<void> _move(WidgetRef ref, List<BibleStudyResource> items, int from, int to) async {
    final List<String> ids = items.map((r) => r.id).toList();
    final String id = ids.removeAt(from);
    ids.insert(to, id);
    await ref.read(resourcesRepositoryProvider).reorder(ids);
    ref.invalidate(courseResourcesProvider(courseId));
  }

  Widget _addMenu(BuildContext context, WidgetRef ref, List<BibleStudyResource> items) {
    return PopupMenuButton<ResourceKind>(
      tooltip: 'Add a PDF, audio, video or link',
      onSelected: (k) => unawaited(_add(context, ref, k, items)),
      itemBuilder: (context) => [
        for (final ResourceKind k in ResourceKind.values)
          PopupMenuItem(
            value: k,
            child: Row(children: [Icon(_kindIcon(k), size: 18), const SizedBox(width: AppSpacing.sm), Text(_kindLabel(k))]),
          ),
      ],
      child: IgnorePointer(
        child: FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add resource'),
          onPressed: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final asyncItems = ref.watch(courseResourcesProvider(courseId));
    return asyncItems.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => const Center(child: Text("Couldn't load resources.")),
      data: (items) {
        if (items.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('No resources yet', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Add a PDF, audio, video or link. Members see them in the Prayer Watch app.',
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.md),
                _addMenu(context, ref, items),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text('${items.length} ${items.length == 1 ? 'resource' : 'resources'}', style: text.bodyMedium),
                const Spacer(),
                _addMenu(context, ref, items),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final BibleStudyResource r = items[i];
                  return ListTile(
                    leading: Icon(_kindIcon(r.kind)),
                    title: Text(r.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${_kindLabel(r.kind)} · ${_belongsTo(r)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Move ${r.title} up',
                          icon: const Icon(Icons.arrow_upward, size: 18),
                          onPressed: i == 0 ? null : () => _move(ref, items, i, i - 1),
                        ),
                        IconButton(
                          tooltip: 'Move ${r.title} down',
                          icon: const Icon(Icons.arrow_downward, size: 18),
                          onPressed: i == items.length - 1 ? null : () => _move(ref, items, i, i + 1),
                        ),
                        IconButton(
                          tooltip: 'Delete ${r.title}',
                          icon: Icon(Icons.delete_outline, size: 18, color: scheme.error),
                          onPressed: () => _delete(context, ref, r),
                        ),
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

class _ResourceForm extends ConsumerStatefulWidget {
  const _ResourceForm({
    required this.courseId,
    required this.kind,
    required this.days,
    required this.sortOrder,
    required this.onBackgroundUpload,
  });

  final String courseId;
  final ResourceKind kind;
  final List<BibleStudyLesson> days;
  final int sortOrder;

  /// Audio and video upload after the dialog closes; this reports the outcome.
  final void Function(String title, Future<void> upload) onBackgroundUpload;

  @override
  ConsumerState<_ResourceForm> createState() => _ResourceFormState();
}

class _ResourceFormState extends ConsumerState<_ResourceForm> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _url = TextEditingController();
  String? _lessonId;
  XFile? _file;
  String? _fileError;
  String? _saveError;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _url.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final XTypeGroup group = switch (widget.kind) {
      ResourceKind.pdf => _pdfFiles,
      ResourceKind.audio => _audioFiles,
      _ => _videoFiles,
    };
    final XFile? picked = await openFile(acceptedTypeGroups: [group]);
    if (picked == null) return;
    setState(() {
      _file = picked;
      _fileError = null;
      if (_title.text.trim().isEmpty) _title.text = picked.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
    });
  }

  Future<void> _save() async {
    final bool fieldsOk = _form.currentState!.validate();
    if (widget.kind != ResourceKind.link && _file == null) {
      setState(() => _fileError = 'Choose a file first');
      return;
    }
    if (!fieldsOk) return;
    final ResourcesRepository repo = ref.read(resourcesRepositoryProvider);
    final String title = _title.text.trim();
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      switch (widget.kind) {
        case ResourceKind.link:
          await repo.create(
            courseId: widget.courseId, lessonId: _lessonId, kind: ResourceKind.link,
            title: title, url: _url.text.trim(), sortOrder: widget.sortOrder,
          );
        case ResourceKind.pdf:
          final int size = await _file!.length();
          if (size > ResourcesRepository.maxPdfBytes) {
            setState(() {
              _saving = false;
              _fileError = 'This PDF is over 20 MB. Choose a smaller file.';
            });
            return;
          }
          final up = await repo.uploadPdf(widget.courseId, _file!.name, await _file!.readAsBytes());
          await repo.create(
            courseId: widget.courseId, lessonId: _lessonId, kind: ResourceKind.pdf,
            title: title, url: up.url, storagePath: up.path, sortOrder: widget.sortOrder,
          );
        case ResourceKind.audio:
        case ResourceKind.video:
          final media = ref.read(mediaServerRemoteDataSourceProvider);
          final XFile file = _file!;
          final MediaResourceAdd added = await addMediaResource(
            repo: repo,
            createItem: (t) => media.createMediaItem(title: t, contentType: 'study'),
            uploadInto: (id) => media.uploadMedia(file: file, title: title, contentType: 'study', replaceItemId: id),
            deleteItem: media.deleteMediaItem,
            keepOnError: (e) => e is MediaUploadPaused,
            mediaBase: Env.mediaServerBaseUrl,
            courseId: widget.courseId,
            lessonId: _lessonId,
            kind: widget.kind,
            title: title,
            sortOrder: widget.sortOrder,
          );
          widget.onBackgroundUpload(title, added.upload);
      }
      ref.invalidate(courseResourcesProvider(widget.courseId));
      if (mounted) Navigator.of(context).pop();
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveError = "Couldn't save this resource. Check the connection and try again. ($e)";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _title,
            maxLength: 150,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Give it a title' : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String?>(
            initialValue: _lessonId,
            decoration: const InputDecoration(labelText: 'Belongs to'),
            items: [
              const DropdownMenuItem<String?>(child: Text('Whole course')),
              for (int i = 0; i < widget.days.length; i++)
                DropdownMenuItem<String?>(
                  value: widget.days[i].id,
                  child: Text('Day ${i + 1}: ${widget.days[i].title}', overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => setState(() => _lessonId = v),
          ),
          const SizedBox(height: AppSpacing.md),
          if (widget.kind == ResourceKind.link)
            TextFormField(
              controller: _url,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(labelText: 'Web address', hintText: 'https://'),
              validator: (v) {
                final String s = (v ?? '').trim();
                if (s.isEmpty) return 'Enter the web address';
                final Uri? u = Uri.tryParse(s);
                if (!s.startsWith('https://') || u == null || u.host.isEmpty) {
                  return 'Use an address that starts with https://';
                }
                return null;
              },
            )
          else
            Row(
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.attach_file, size: 18),
                  label: Text(_file == null ? 'Choose file' : 'Change file'),
                  onPressed: _saving ? null : _pick,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    _fileError ?? _file?.name ?? (widget.kind == ResourceKind.pdf ? 'PDF, up to 20 MB' : 'No file chosen'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: _fileError != null ? scheme.error : scheme.onSurfaceVariant),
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
              TextButton(
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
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
