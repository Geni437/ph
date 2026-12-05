/// Where one upload to the media server stands, for the library rows.
enum MediaUploadPhase {
  /// Queued behind another upload (they go one at a time).
  waiting,

  /// A video being made smaller before it is sent.
  compressing,

  /// Being sent.
  sending,

  /// Stopped after the connection kept failing (or the app closed); continues
  /// from where it got to when resumed.
  paused,
}

class MediaUpload {
  const MediaUpload({required this.mediaItemId, required this.title, required this.phase, this.progress = 0});

  final String mediaItemId;
  final String title;
  final MediaUploadPhase phase;

  /// 0.0-1.0.
  final double progress;

  MediaUpload copyWith({MediaUploadPhase? phase, double? progress}) => MediaUpload(
    mediaItemId: mediaItemId,
    title: title,
    phase: phase ?? this.phase,
    progress: progress ?? this.progress,
  );
}

/// The upload stopped but is kept: `MediaServerRemoteDataSource.resumeUpload`
/// continues it from where it got to.
class MediaUploadPaused implements Exception {
  MediaUploadPaused(this.mediaItemId, this.cause);

  final String mediaItemId;
  final Object cause;

  @override
  String toString() => 'Upload paused. Resume it when the connection is back.';
}

/// The item was deleted, so its upload was stopped.
class MediaUploadCancelled implements Exception {
  @override
  String toString() => 'Upload stopped: the item was deleted.';
}

/// What is needed to continue an upload, also after the app restarts.
class PendingMediaUpload {
  PendingMediaUpload({
    required this.mediaItemId,
    required this.uploadUrl,
    required this.path,
    required this.name,
    required this.mimeType,
    required this.length,
    required this.title,
    required this.replacing,
    this.previousFilePath,
    this.sourcePath,
    this.sourceLength,
  });

  factory PendingMediaUpload.fromJson(Map<String, dynamic> json) => PendingMediaUpload(
    mediaItemId: json['mediaItemId'] as String,
    uploadUrl: json['uploadUrl'] as String,
    path: json['path'] as String,
    name: json['name'] as String,
    mimeType: json['mimeType'] as String,
    length: json['length'] as int,
    title: json['title'] as String,
    replacing: json['replacing'] as bool? ?? false,
    previousFilePath: json['previousFilePath'] as String?,
    sourcePath: json['sourcePath'] as String?,
    sourceLength: json['sourceLength'] as int?,
  );

  final String mediaItemId;
  String uploadUrl;
  final String path;
  final String name;
  final String mimeType;
  final int length;
  final String title;
  final bool replacing;

  /// The file a replacement swaps out: the upload is finished once the item
  /// points at a different one.
  final String? previousFilePath;

  /// When [path] is a compressed copy: the file that was picked.
  final String? sourcePath;
  final int? sourceLength;

  /// The same file (and target) picked again resumes this upload.
  String get key => '${sourcePath ?? path}|${sourceLength ?? length}|${replacing ? mediaItemId : ''}';

  Map<String, dynamic> toJson() => {
    'mediaItemId': mediaItemId,
    'uploadUrl': uploadUrl,
    'path': path,
    'name': name,
    'mimeType': mimeType,
    'length': length,
    'title': title,
    'replacing': replacing,
    'previousFilePath': previousFilePath,
    'sourcePath': sourcePath,
    'sourceLength': sourceLength,
  };
}
