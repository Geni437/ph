import 'dart:convert';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';

import '../../../../core/config/env.dart';
import '../../domain/entities/hosted_playback.dart';
import '../../domain/entities/tv_channel.dart';

/// Talks to the self-hosted media server (`server/api`) — Phase 1 of the
/// broadcasting plan. A thin, hand-rolled tus-protocol client rather than a
/// pub.dev package: the one available Dart tus client pins an old `http`
/// constraint that risks a dependency conflict, and the protocol itself
/// (create, then PATCH chunks by offset) is small enough to own directly —
/// same "no well-maintained SDK, so write the thin client ourselves"
/// reasoning already used for `google_play_client.ts`/`paypal_client.ts`.
class MediaServerRemoteDataSource {
  MediaServerRemoteDataSource(this._dio);

  final Dio _dio;

  static const int _chunkSizeBytes = 5 * 1024 * 1024;
  static const String _tusResumableVersion = '1.0.0';

  String get _baseUrl => Env.mediaServerBaseUrl;

  Map<String, String> get _authHeaders => Env.mediaServerAdminToken.isEmpty
      ? const {}
      : {'Authorization': 'Bearer ${Env.mediaServerAdminToken}'};

  /// Creates the `media_items` row (`status: processing`) and returns its id.
  Future<String> createMediaItem({
    required String title,
    String? description,
    String? category,
    String? contentType,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_baseUrl/api/media',
      data: {
        'title': title,
        if (description != null && description.isNotEmpty) 'description': description,
        if (category != null && category.isNotEmpty) 'category': category,
        if (contentType != null && contentType.isNotEmpty) 'contentType': contentType,
      },
      options: Options(headers: _authHeaders),
    );
    return response.data!['id'] as String;
  }

  /// Uploads [file] via the tus protocol, tied to [mediaItemId] (the server's
  /// `onUploadFinish` hook moves it into permanent storage and flips the row
  /// to `ready`). Returns the public URL once upload + server-side move
  /// complete. [onProgress] reports 0.0-1.0.
  Future<String> uploadFile({
    required String mediaItemId,
    required XFile file,
    void Function(double progress)? onProgress,
  }) async {
    final int length = await file.length();
    final String uploadUrl = await _createUpload(
      mediaItemId: mediaItemId,
      fileName: file.name,
      mimeType: file.mimeType ?? _mimeFromName(file.name),
      length: length,
    );

    int offset = 0;
    while (offset < length) {
      final int end = (offset + _chunkSizeBytes).clamp(0, length);
      final Uint8List chunk = await _readRange(file, offset, end);
      offset = await _patchChunk(uploadUrl: uploadUrl, offset: offset, chunk: chunk);
      onProgress?.call(offset / length);
    }

    final response = await _dio.get<Map<String, dynamic>>('$_baseUrl/api/media/$mediaItemId');
    final String filePath = response.data!['file_path'] as String;
    return '$_baseUrl/$filePath';
  }

  Future<Uint8List> _readRange(XFile file, int start, int end) async {
    final BytesBuilder builder = BytesBuilder(copy: false);
    await for (final chunk in file.openRead(start, end)) {
      builder.add(chunk);
    }
    return builder.takeBytes();
  }

  Future<String> _createUpload({
    required String mediaItemId,
    required String fileName,
    required String mimeType,
    required int length,
  }) async {
    final String metadata = _encodeTusMetadata({
      'mediaItemId': mediaItemId,
      'filename': fileName,
      'filetype': mimeType,
    });

    final response = await _dio.post<void>(
      '$_baseUrl/uploads',
      options: Options(
        headers: {
          ..._authHeaders,
          'Tus-Resumable': _tusResumableVersion,
          'Upload-Length': length.toString(),
          'Upload-Metadata': metadata,
        },
        validateStatus: (status) => status == 201,
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );

    final String? location = response.headers.value('location');
    if (location == null) {
      throw StateError('Media server did not return an upload location.');
    }
    return location.startsWith('http') ? location : '$_baseUrl$location';
  }

  Future<int> _patchChunk({
    required String uploadUrl,
    required int offset,
    required Uint8List chunk,
  }) async {
    final response = await _dio.patch<void>(
      uploadUrl,
      data: Stream.fromIterable([chunk]),
      options: Options(
        headers: {
          ..._authHeaders,
          'Tus-Resumable': _tusResumableVersion,
          'Upload-Offset': offset.toString(),
          'Content-Type': 'application/offset+octet-stream',
          Headers.contentLengthHeader: chunk.length.toString(),
        },
        validateStatus: (status) => status == 204,
        // Each chunk is 5 MB — generous enough for a slow church-office
        // uplink without letting one stalled chunk hang forever.
        sendTimeout: const Duration(minutes: 2),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    final String? newOffset = response.headers.value('upload-offset');
    if (newOffset == null) {
      throw StateError('Media server did not confirm the new upload offset.');
    }
    return int.parse(newOffset);
  }

  static final RegExp _fileUrlId = RegExp(
    r'/files/([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})\.[A-Za-z0-9]+$',
  );

  /// [url] is what a sermon stores (the original upload). Anything that isn't
  /// one of this server's files plays as-is.
  Future<HostedPlayback> resolvePlayback(String url) async {
    final RegExpMatch? match = _fileUrlId.firstMatch(url);
    if (!Env.isMediaServerConfigured || !url.startsWith(_baseUrl) || match == null) {
      return HostedPlayback(url: url);
    }
    final response = await _dio.get<Map<String, dynamic>>('$_baseUrl/api/media/${match.group(1)}');
    final String? hlsPath = response.data!['hls_path'] as String?;
    final String? status = response.data!['transcode_status'] as String?;
    if (hlsPath != null && status == 'ready') return HostedPlayback(url: '$_baseUrl/$hlsPath');
    return HostedPlayback(url: url, preparing: status == 'pending' || status == 'processing');
  }

  Future<List<MediaServerItem>> listMediaItems() async {
    final response = await _dio.get<List<dynamic>>('$_baseUrl/api/media');
    return response.data!
        .map((json) => MediaServerItem.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<TvScheduleEntry>> listTvSchedule() async {
    final response = await _dio.get<List<dynamic>>('$_baseUrl/api/tv/schedule');
    return response.data!
        .map((json) => TvScheduleEntry.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Exactly one of [dayOfWeek] (weekly, 0 = Sunday) or [airDate]
  /// (`YYYY-MM-DD`, once). [startTime] is `HH:MM`, 24-hour.
  Future<TvScheduleEntry> createTvScheduleEntry({
    required String mediaItemId,
    required String startTime,
    int? dayOfWeek,
    String? airDate,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_baseUrl/api/tv/schedule',
      data: {
        'mediaItemId': mediaItemId,
        'startTime': startTime,
        'dayOfWeek': ?dayOfWeek,
        'airDate': ?airDate,
      },
      options: Options(headers: _authHeaders),
    );
    return TvScheduleEntry.fromJson(response.data!);
  }

  Future<void> deleteTvScheduleEntry(String id) async {
    await _dio.delete<void>(
      '$_baseUrl/api/tv/schedule/$id',
      options: Options(headers: _authHeaders),
    );
  }

  // file_selector on Windows doesn't report a MIME type.
  static String _mimeFromName(String name) {
    final String ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    return switch (ext) {
      'mp4' || 'm4v' => 'video/mp4',
      'mov' => 'video/quicktime',
      'mkv' => 'video/x-matroska',
      'webm' => 'video/webm',
      'mp3' => 'audio/mpeg',
      'm4a' => 'audio/mp4',
      'wav' => 'audio/wav',
      'aac' => 'audio/aac',
      _ => 'application/octet-stream',
    };
  }

  String _encodeTusMetadata(Map<String, String> metadata) {
    return metadata.entries
        .map((entry) => '${entry.key} ${base64.encode(utf8.encode(entry.value))}')
        .join(',');
  }
}
