import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/premium_toast.dart';
import '../../features/live_church/data/datasources/media_server_remote_datasource.dart';
import '../../features/live_church/domain/entities/tv_channel.dart';
import '../../features/live_church/presentation/providers/media_server_provider.dart';
import 'media_item_actions.dart';

export '../../features/live_church/data/datasources/media_upload.dart';

/// Every unfinished upload to the media server, by media item id. The first
/// read lists those a previous run of the app left paused.
final Provider<Map<String, MediaUpload>> mediaUploadsProvider = Provider<Map<String, MediaUpload>>((ref) {
  final MediaServerRemoteDataSource datasource = ref.watch(mediaServerRemoteDataSourceProvider);
  void changed() => ref.invalidateSelf();
  datasource.uploads.addListener(changed);
  ref.onDispose(() => datasource.uploads.removeListener(changed));
  unawaited(datasource.restorePausedUploads().catchError((Object _) {}));
  return datasource.uploads.value;
});

/// Keeps a library list showing new uploads (their item is created when the
/// upload is queued) and finished ones. Call from the library's build.
void refreshLibraryOnUploads(WidgetRef ref) {
  ref.listen<Map<String, MediaUpload>>(mediaUploadsProvider, (previous, next) {
    if (!setEquals(previous?.keys.toSet(), next.keys.toSet())) ref.invalidate(mediaServerItemsProvider);
  });
}

/// A library row's upload line, or null when the item has nothing pending.
String? mediaUploadLine(MediaServerItem item, MediaUpload? upload) {
  if (upload != null) {
    final int percent = (upload.progress * 100).floor();
    return switch (upload.phase) {
      MediaUploadPhase.waiting => 'Waiting to upload',
      // A video bigger than the server can use is made 720p first.
      MediaUploadPhase.compressing => 'Making it smaller $percent%',
      MediaUploadPhase.sending => 'Uploading $percent%',
      MediaUploadPhase.paused => 'Upload paused at $percent%',
    };
  }
  // Short: it shares a library row with the title. Uploading the same file
  // again continues it; the row's menu deletes it.
  if (item.status == 'processing') return "Upload didn't finish";
  if (item.status == 'failed') return 'Upload failed';
  return null;
}

/// Continues a paused upload.
class ResumeUploadButton extends ConsumerWidget {
  const ResumeUploadButton({super.key, required this.upload, this.color});

  final MediaUpload upload;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      tooltip: 'Resume uploading "${upload.title}"',
      icon: Icon(Icons.file_upload_outlined, size: 18, color: color),
      onPressed: () => _report(
        context,
        ref,
        upload.title,
        ref.read(mediaServerRemoteDataSourceProvider).resumeUpload(upload.mediaItemId),
      ),
    );
  }
}

/// Queues [files] for upload (they go one at a time) and reports each one's
/// outcome. [doneMessage] says what an uploaded file is now part of. With
/// [sectionId], each file joins the end of that TV playlist section.
void startMediaUploads(
  BuildContext context,
  WidgetRef ref,
  List<XFile> files, {
  required String contentType,
  String Function(String title)? doneMessage,
  String? sectionId,
}) {
  final MediaServerRemoteDataSource datasource = ref.read(mediaServerRemoteDataSourceProvider);
  for (final XFile file in files) {
    final String title = file.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
    _report(
      context,
      ref,
      title,
      datasource.uploadMedia(file: file, title: title, contentType: contentType, sectionId: sectionId),
      doneMessage: doneMessage,
    );
  }
}

void _report(
  BuildContext context,
  WidgetRef ref,
  String title,
  Future<Object?> upload, {
  String Function(String title)? doneMessage,
}) {
  unawaited(
    upload.then(
      (_) {
        ref
          ..invalidate(mediaServerItemsProvider)
          ..invalidate(tvSectionsProvider)
          ..invalidate(tvPlanProvider);
        if (context.mounted) showPremiumToast(context, doneMessage?.call(title) ?? 'Uploaded "$title"');
      },
      onError: (Object error) {
        if (error is MediaUploadCancelled) return;
        if (context.mounted) showPremiumToast(context, '"$title": ${mediaErrorMessage(error)}');
      },
    ),
  );
}
