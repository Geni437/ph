import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theming/app_spacing.dart';
import '../../core/widgets/admin_confirm_dialog.dart';
import '../../features/live_church/data/datasources/media_upload.dart';
import '../../features/live_church/domain/entities/tv_channel.dart';
import '../../features/live_church/presentation/providers/media_server_provider.dart';
import 'admin_desktop_toast.dart';
import 'admin_field.dart';
import 'admin_form_dialog.dart';
import 'media_upload_status.dart';

/// What a media item is for, in the admin's words.
const Map<String, String> mediaTypeLabels = {
  'radio_track': 'Radio track (plays in the rotation)',
  'jingle': 'Jingle or sound effect (radio cartwall)',
  'tv_filler': 'TV video in a section (plays in the loop)',
  'other': 'TV video (plays in the loop)',
  'sermon': 'Sermon',
  'message': 'Message',
};

const XTypeGroup _mediaFiles = XTypeGroup(
  label: 'audio or video',
  extensions: ['mp3', 'm4a', 'wav', 'aac', 'ogg', 'flac', 'mp4', 'mov', 'm4v', 'mkv', 'webm'],
);

String mediaErrorMessage(Object error) {
  if (error is DioException) {
    final Object? data = error.response?.data;
    if (data is Map && data['error'] is String) return data['error'] as String;
    if (error.response?.statusCode == 401) return "The media server refused this build's upload token.";
    if (error.response == null) return "Couldn't reach the media server.";
  }
  if (error is StateError) return error.message;
  if (error is MediaUploadPaused) {
    final Object cause = error.cause;
    // A refused token isn't fixed by waiting for a better connection.
    if (cause is DioException && (cause.response?.statusCode == 401 || cause.response?.statusCode == 403)) {
      return 'Upload paused. ${mediaErrorMessage(cause)}';
    }
    return error.toString();
  }
  if (error is MediaUploadCancelled) return error.toString();
  return 'Something went wrong. Please try again.';
}

/// A screen's own entry at the top of [MediaItemActions]' menu.
class MediaMenuAction {
  const MediaMenuAction({required this.icon, required this.label, required this.onSelected});

  final IconData icon;
  final String label;
  final VoidCallback onSelected;
}

/// The manage menu for one uploaded file: edit its details, replace the file
/// (keeping its title and schedule slots), or delete it everywhere.
class MediaItemActions extends ConsumerWidget {
  const MediaItemActions({
    required this.item,
    this.onChanged,
    this.color,
    this.speechCleanup = false,
    this.extraActions = const [],
    super.key,
  });

  final MediaServerItem item;

  /// After an edit, replace or delete (the item lists are refreshed already).
  final VoidCallback? onChanged;
  final Color? color;

  /// Offers "Clean up speech": the radio cleans the item's speech as it plays
  /// it (talks and sermons; never music).
  final bool speechCleanup;

  /// Shown first, e.g. the Radio's "Schedule at a set time".
  final List<MediaMenuAction> extraActions;

  void _refresh(WidgetRef ref) {
    ref
      ..invalidate(mediaServerItemsProvider)
      ..invalidate(tvScheduleProvider)
      ..invalidate(radioScheduleProvider)
      ..invalidate(radioQueueProvider)
      ..invalidate(tvSectionsProvider)
      ..invalidate(tvPlanProvider);
    onChanged?.call();
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) => showAdminFormDialog(
    context: context,
    title: 'Edit file details',
    child: _EditMediaForm(
      item: item,
      onSaved: () {
        _refresh(ref);
        Navigator.of(context).pop();
      },
    ),
  );

  Future<void> _replace(BuildContext context, WidgetRef ref) async {
    final XFile? picked = await openFile(acceptedTypeGroups: [_mediaFiles]);
    if (picked == null || !context.mounted) return;
    final bool? done = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _ReplaceProgressDialog(item: item, file: picked),
    );
    if (done ?? false) {
      _refresh(ref);
      if (context.mounted) showAdminDesktopToast(context, 'Replaced the file for "${item.title}"');
    }
  }

  Future<void> _toggleSpeech(BuildContext context, WidgetRef ref) async {
    final bool on = !item.speechCleanup;
    try {
      await ref.read(mediaServerRemoteDataSourceProvider).updateMediaItem(item.id, speechCleanup: on);
      _refresh(ref);
      if (context.mounted) {
        showAdminDesktopToast(
          context,
          on ? 'The radio cleans up the speech in "${item.title}"' : 'The radio plays "${item.title}" as it is',
        );
      }
    } on Object catch (error) {
      if (context.mounted) showAdminDesktopToast(context, mediaErrorMessage(error), isError: true);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final datasource = ref.read(mediaServerRemoteDataSourceProvider);
    MediaUsage? usage;
    try {
      usage = await datasource.mediaUsage(item.id);
    } on Object {
      usage = null; // Still allow deleting; just without the details.
    }
    if (!context.mounted) return;
    final List<String> uses = [
      if ((usage?.tvSchedule ?? 0) > 0) '${usage!.tvSchedule} TV schedule slot${usage.tvSchedule == 1 ? '' : 's'}',
      if ((usage?.radioSchedule ?? 0) > 0)
        '${usage!.radioSchedule} radio programme slot${usage.radioSchedule == 1 ? '' : 's'}',
      if ((usage?.radioQueue ?? 0) > 0) 'the radio’s play-next queue',
    ];
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete "${item.title}"?',
      message: uses.isEmpty
          ? 'The file is removed from the media server. This can’t be undone.'
          : 'It is also removed from ${uses.join(', ')}. The file is deleted from the media server. '
                'This can’t be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    try {
      await datasource.deleteMediaItem(item.id);
      _refresh(ref);
      if (context.mounted) showAdminDesktopToast(context, 'Deleted "${item.title}"');
    } on Object catch (error) {
      if (context.mounted) showAdminDesktopToast(context, mediaErrorMessage(error), isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      tooltip: 'Manage "${item.title}"',
      icon: Icon(Icons.more_horiz, color: color ?? scheme.onSurfaceVariant),
      onSelected: (choice) => switch (choice) {
        _ when choice.startsWith('extra:') => extraActions[int.parse(choice.substring(6))].onSelected(),
        'edit' => _edit(context, ref),
        'replace' => _replace(context, ref),
        'speech' => _toggleSpeech(context, ref),
        _ => _delete(context, ref),
      },
      itemBuilder: (context) => [
        for (final (int i, MediaMenuAction a) in extraActions.indexed)
          PopupMenuItem(value: 'extra:$i', child: _MenuRow(a.icon, a.label)),
        if (extraActions.isNotEmpty) const PopupMenuDivider(),
        const PopupMenuItem(value: 'edit', child: _MenuRow(Icons.edit_outlined, 'Edit details')),
        const PopupMenuItem(value: 'replace', child: _MenuRow(Icons.swap_horiz, 'Replace the file')),
        if (speechCleanup)
          CheckedPopupMenuItem(value: 'speech', checked: item.speechCleanup, child: const Text('Clean up speech')),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'delete',
          child: _MenuRow(Icons.delete_outline, 'Delete', color: scheme.error),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label, {this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: AppSpacing.md),
      Flexible(
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: color == null ? null : TextStyle(color: color),
        ),
      ),
    ],
  );
}

class _EditMediaForm extends ConsumerStatefulWidget {
  const _EditMediaForm({required this.item, required this.onSaved});

  final MediaServerItem item;
  final VoidCallback onSaved;

  @override
  ConsumerState<_EditMediaForm> createState() => _EditMediaFormState();
}

class _EditMediaFormState extends ConsumerState<_EditMediaForm> {
  late final TextEditingController _title = TextEditingController(text: widget.item.title);
  late final TextEditingController _description = TextEditingController(text: widget.item.description ?? '');
  late String _type = widget.item.contentType;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) return setState(() => _error = 'A title is required.');
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(mediaServerRemoteDataSourceProvider)
          .updateMediaItem(
            widget.item.id,
            title: _title.text.trim(),
            description: _description.text.trim(),
            contentType: _type == widget.item.contentType ? null : _type,
          );
      widget.onSaved();
    } on Object catch (error) {
      if (mounted) setState(() => _error = mediaErrorMessage(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminField(label: 'Title', controller: _title),
        const SizedBox(height: AppSpacing.md),
        AdminField(label: 'Description', controller: _description, maxLines: 3),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String>(
          initialValue: mediaTypeLabels.containsKey(_type) ? _type : null,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Used as',
            helperText: 'Moving a file to another use keeps it, just elsewhere.',
          ),
          items: [
            for (final MapEntry<String, String> e in mediaTypeLabels.entries)
              DropdownMenuItem(
                value: e.key,
                child: Text(e.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (t) => setState(() => _type = t ?? _type),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        const SizedBox(height: AppSpacing.lg),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save changes')),
        ),
      ],
    );
  }
}

/// Uploads the new file straight into the existing item; pops true when done.
class _ReplaceProgressDialog extends ConsumerStatefulWidget {
  const _ReplaceProgressDialog({required this.item, required this.file});

  final MediaServerItem item;
  final XFile file;

  @override
  ConsumerState<_ReplaceProgressDialog> createState() => _ReplaceProgressDialogState();
}

class _ReplaceProgressDialogState extends ConsumerState<_ReplaceProgressDialog> {
  double _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _upload());
  }

  Future<void> _upload() async {
    setState(() => _error = null);
    try {
      await ref
          .read(mediaServerRemoteDataSourceProvider)
          .uploadMedia(
            file: widget.file,
            title: widget.item.title,
            replaceItemId: widget.item.id,
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          );
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) setState(() => _error = mediaErrorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final MediaUpload? upload = ref.watch(mediaUploadsProvider.select((u) => u[widget.item.id]));
    final bool waiting = upload?.phase == MediaUploadPhase.waiting;
    final bool compressing = upload?.phase == MediaUploadPhase.compressing;
    return AlertDialog(
      title: Text('Replacing "${widget.item.title}"'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Uploading ${widget.file.name}. It keeps its title and every schedule slot; '
              'the old file is removed once the new one is in.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            LinearProgressIndicator(
              value: _error != null || waiting ? null : (compressing ? upload!.progress : _progress),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error ??
                  (waiting
                      ? 'Waiting for the uploads ahead of it…'
                      : compressing
                      ? 'Making the video smaller first… ${(upload!.progress * 100).round()}%'
                      : '${(_progress * 100).round()}%'),
              style: text.bodySmall?.copyWith(color: _error == null ? null : Theme.of(context).colorScheme.error),
            ),
          ],
        ),
      ),
      actions: [
        if (_error != null) TextButton(onPressed: _upload, child: const Text('Resume')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(_error == null ? 'Keep uploading in the background' : 'Close'),
        ),
      ],
    );
  }
}
