import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theming/app_spacing.dart';

const String avatarsBucket = 'avatars';

String _avatarExtensionFor(String fileName) {
  final int dot = fileName.lastIndexOf('.');
  if (dot == -1 || dot == fileName.length - 1) return 'jpg';
  return fileName.substring(dot + 1).toLowerCase();
}

String _avatarMimeTypeFor(String extension) => switch (extension) {
  'png' => 'image/png',
  'webp' => 'image/webp',
  'gif' => 'image/gif',
  _ => 'image/jpeg',
};

/// Uploads a picked profile photo to the `avatars` bucket under the
/// given user's own folder (required by that bucket's self-insert RLS
/// policy) and returns its public URL.
Future<String> uploadAvatarImage({
  required SupabaseClient client,
  required String userId,
  required XFile file,
}) async {
  final bytes = await file.readAsBytes();
  final String extension = _avatarExtensionFor(file.name);
  final String path = '$userId/${DateTime.now().microsecondsSinceEpoch}.$extension';
  await client.storage
      .from(avatarsBucket)
      .uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(contentType: _avatarMimeTypeFor(extension)),
      );
  return client.storage.from(avatarsBucket).getPublicUrl(path);
}

/// Shows a "Take Photo" / "Choose from Gallery" sheet and returns the
/// picked file, or `null` if the member backed out. Deliberately
/// doesn't upload anything itself — during registration there's no
/// signed-in user yet to scope the upload to, so the caller decides
/// when (and whether) to actually upload.
Future<XFile?> pickAvatarSource(BuildContext context) {
  return showModalBottomSheet<XFile?>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Take Photo'),
            onTap: () async {
              final XFile? file = await ImagePicker().pickImage(
                source: ImageSource.camera,
                maxWidth: 1024,
                imageQuality: 85,
              );
              if (context.mounted) Navigator.of(context).pop(file);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from Gallery'),
            onTap: () async {
              final XFile? file = await ImagePicker().pickImage(
                source: ImageSource.gallery,
                maxWidth: 1024,
                imageQuality: 85,
              );
              if (context.mounted) Navigator.of(context).pop(file);
            },
          ),
        ],
      ),
    ),
  );
}

/// A circular photo with a camera-badge button that opens
/// [pickAvatarSource] — shows, in priority order, [localImageBytes]
/// (a just-picked photo not uploaded yet, e.g. mid-registration),
/// [currentUrl] (an already-uploaded photo), [fallbackInitial] (e.g. a
/// member's own name initial, when one is known), or a placeholder
/// person icon. [isBusy] overlays a spinner while a caller-driven
/// upload is in flight.
class AvatarPicker extends StatelessWidget {
  const AvatarPicker({
    required this.onPicked,
    this.currentUrl,
    this.localImageBytes,
    this.fallbackInitial,
    this.isBusy = false,
    this.radius = 48,
    super.key,
  });

  final ValueChanged<XFile> onPicked;
  final String? currentUrl;
  final Uint8List? localImageBytes;
  final String? fallbackInitial;
  final bool isBusy;
  final double radius;

  Future<void> _pick(BuildContext context) async {
    final XFile? file = await pickAvatarSource(context);
    if (file != null) onPicked(file);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Uint8List? bytes = localImageBytes;
    final String? url = currentUrl;

    return Stack(
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: scheme.secondaryContainer,
          backgroundImage: bytes != null
              ? MemoryImage(bytes)
              : (url != null ? NetworkImage(url) : null),
          child: bytes == null && url == null
              ? (fallbackInitial != null && fallbackInitial!.isNotEmpty
                    ? Text(
                        fallbackInitial!.toUpperCase(),
                        style: TextStyle(
                          fontSize: radius * 0.7,
                          color: scheme.onSecondaryContainer,
                        ),
                      )
                    : Icon(
                        Icons.person_outline,
                        size: radius,
                        color: scheme.onSecondaryContainer,
                      ))
              : null,
        ),
        if (isBusy)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.4),
              ),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Material(
            color: scheme.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: isBusy ? null : () => _pick(context),
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.xs),
                child: Icon(Icons.photo_camera, size: 18, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
