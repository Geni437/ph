import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/live_church/presentation/providers/media_server_provider.dart';
import '../config/env.dart';
import '../theming/app_spacing.dart';

const XTypeGroup _mediaTypeGroup = XTypeGroup(
  label: 'video or audio',
  extensions: ['mp4', 'mov', 'm4v', 'mkv', 'webm', 'mp3', 'm4a', 'wav', 'aac'],
);

/// Same "pick, upload, fill the URL field" pattern as
/// `PremiumImagePickerField`, but for sermon/message video+audio files
/// uploaded to the self-hosted media server (`server/`, Phase 1 of the
/// broadcasting plan) rather than Supabase Storage — these files are far
/// larger, so this shows real upload progress rather than a plain spinner.
class PremiumMediaUploadField extends ConsumerStatefulWidget {
  const PremiumMediaUploadField({
    required this.label,
    required this.controller,
    required this.titleForUpload,
    this.category,
    this.contentType,
    this.onChanged,
    super.key,
  });

  final String label;
  final TextEditingController controller;

  /// Read lazily at upload time (e.g. the form's current title field),
  /// since the media server needs a title when the row is created.
  final String Function() titleForUpload;
  final String? category;
  final String? contentType;
  final ValueChanged<String>? onChanged;

  @override
  ConsumerState<PremiumMediaUploadField> createState() =>
      _PremiumMediaUploadFieldState();
}

class _PremiumMediaUploadFieldState
    extends ConsumerState<PremiumMediaUploadField> {
  bool _isUploading = false;
  double _progress = 0;
  String? _errorText;

  Future<void> _pickAndUpload() async {
    if (!Env.isMediaServerConfigured) {
      setState(() => _errorText = 'Media server is not configured.');
      return;
    }

    final XFile? picked = await openFile(acceptedTypeGroups: [_mediaTypeGroup]);
    if (picked == null) return;

    setState(() {
      _isUploading = true;
      _progress = 0;
      _errorText = null;
    });

    try {
      final datasource = ref.read(mediaServerRemoteDataSourceProvider);
      final String title = widget.titleForUpload().trim();
      final String mediaItemId = await datasource.createMediaItem(
        title: title.isEmpty ? picked.name : title,
        category: widget.category,
        contentType: widget.contentType,
      );
      final String url = await datasource.uploadFile(
        mediaItemId: mediaItemId,
        file: picked,
        onProgress: (progress) {
          if (mounted) setState(() => _progress = progress);
        },
      );
      widget.controller.text = url;
      widget.onChanged?.call(url);
    } on Object {
      if (mounted) {
        setState(() => _errorText = "Couldn't upload this file. Please try again.");
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final String url = widget.controller.text.trim();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.label, style: textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              onPressed: _isUploading ? null : _pickAndUpload,
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(
                _isUploading
                    ? 'Uploading… ${(_progress * 100).round()}%'
                    : 'Upload file to media server',
              ),
            ),
            if (_isUploading) ...[
              const SizedBox(height: AppSpacing.xs),
              LinearProgressIndicator(value: _progress),
            ],
            if (!_isUploading && url.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                url,
                style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (_errorText != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _errorText!,
                style: textTheme.bodySmall?.copyWith(color: scheme.error),
              ),
            ],
          ],
        );
      },
    );
  }
}
