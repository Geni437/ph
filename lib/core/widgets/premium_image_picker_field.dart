import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../network/supabase_client_provider.dart';
import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';

const String _contentImagesBucket = 'content-images';

String _extensionFor(String fileName) {
  final int dot = fileName.lastIndexOf('.');
  if (dot == -1 || dot == fileName.length - 1) return 'jpg';
  return fileName.substring(dot + 1).toLowerCase();
}

String _mimeTypeFor(String extension) => switch (extension) {
  'png' => 'image/png',
  'webp' => 'image/webp',
  'gif' => 'image/gif',
  _ => 'image/jpeg',
};

/// Replaces pasting an external image URL with an in-app "pick an
/// image, upload it to Supabase Storage" flow — used by every admin
/// authoring form with an image (Sermons, Events, Announcements, Live
/// Stream, Ministries, Church Settings). Writes the resulting public
/// URL into [controller], so every caller's existing "read
/// controller.text.trim() into the image_url/thumbnail_url field"
/// logic needs no change. See migration
/// `00035_create_content_images_bucket.sql`.
class PremiumImagePickerField extends ConsumerStatefulWidget {
  const PremiumImagePickerField({
    required this.label,
    required this.controller,
    required this.storageFolder,
    this.bucket = _contentImagesBucket,
    this.onChanged,
    this.height = 140,
    super.key,
  });

  /// Height of the picture box (the admin's dialogs use a shorter one).
  final double height;

  final String label;
  final TextEditingController controller;

  /// Folder prefix within [bucket], e.g. `'sermons'` or
  /// `'church-settings'` — keeps uploads organized by content type
  /// without needing a bucket per type.
  final String storageFolder;

  /// Defaults to the shared `content-images` bucket (admin-authored
  /// content, e.g. sermons/events/ministries) — pass a different bucket
  /// for a member-facing use (e.g. `community-feed-images`), since
  /// `content-images` only grants admins INSERT.
  final String bucket;
  final ValueChanged<String>? onChanged;

  @override
  ConsumerState<PremiumImagePickerField> createState() => _PremiumImagePickerFieldState();
}

class _PremiumImagePickerFieldState extends ConsumerState<PremiumImagePickerField> {
  bool _isUploading = false;
  String? _errorText;

  Future<void> _pickAndUpload() async {
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return;

    final client = ref.read(supabaseClientProvider);
    if (client == null) {
      setState(() => _errorText = 'Backend is not configured.');
      return;
    }

    setState(() {
      _isUploading = true;
      _errorText = null;
    });

    try {
      final bytes = await picked.readAsBytes();
      final String extension = _extensionFor(picked.name);
      final String path = '${widget.storageFolder}/${DateTime.now().microsecondsSinceEpoch}.$extension';
      await client.storage
          .from(widget.bucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: _mimeTypeFor(extension)),
          );
      final String publicUrl = client.storage.from(widget.bucket).getPublicUrl(path);
      widget.controller.text = publicUrl;
      widget.onChanged?.call(publicUrl);
    } on Object {
      if (mounted) {
        setState(() => _errorText = "Couldn't upload this image. Please try again.");
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _clear() {
    widget.controller.clear();
    widget.onChanged?.call('');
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
            ClipRRect(
              borderRadius: AppRadii.mdRadius,
              child: Stack(
                children: [
                  InkWell(
                    onTap: _isUploading ? null : _pickAndUpload,
                    child: Container(
                      height: widget.height,
                      width: double.infinity,
                      color: scheme.surfaceContainer,
                      child: _buildContent(context, url),
                    ),
                  ),
                  if (url.isNotEmpty && !_isUploading)
                    Positioned(
                      top: AppSpacing.xs,
                      right: AppSpacing.xs,
                      child: _ClearButton(onTap: _clear),
                    ),
                ],
              ),
            ),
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

  Widget _buildContent(BuildContext context, String url) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    if (_isUploading) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (url.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_photo_alternate_outlined, color: scheme.onSurfaceVariant),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Select image',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      height: widget.height,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: (context, url) => Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
      errorWidget: (context, url, error) => Center(
        child: Text(
          "Couldn't load this image",
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: scheme.error),
        ),
      ),
    );
  }
}

class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(AppSpacing.xs),
          child: Icon(Icons.close, size: 16, color: Colors.white),
        ),
      ),
    );
  }
}
