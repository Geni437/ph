import 'dart:convert';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';

import '../../../../core/config/env.dart';
import '../../domain/entities/hosted_playback.dart';
import '../../domain/entities/radio.dart';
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

  // Small enough that one chunk survives a slow or flaky uplink.
  static const int _chunkSizeBytes = 2 * 1024 * 1024;
  static const int _maxConsecutiveFailures = 8;
  static const String _tusResumableVersion = '1.0.0';

  /// Uploads that failed part-way, keyed by file path and size, so retrying
  /// the same file resumes it. Lives as long as this (keep-alive) instance.
  final Map<String, _PendingUpload> _pendingUploads = {};
  final Set<String> _activeUploads = {};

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

  /// Creates the media item and uploads [file] to it via tus, resuming instead
  /// of restarting: a failed chunk is retried from the server's offset (HEAD)
  /// with backoff, and if it still gives up, picking the same file again
  /// continues the same upload and item. Restarting from zero as a new item
  /// on a slow link wasted the uplink and left an orphan row per attempt.
  /// Returns the item id and its public file URL. [onProgress] is 0.0-1.0.
  Future<({String mediaItemId, String url})> uploadMedia({
    required XFile file,
    required String title,
    String? category,
    String? contentType,
    void Function(double progress)? onProgress,
    String? replaceItemId,
  }) async {
    final int length = await file.length();
    final String key = '${file.path}|$length|${replaceItemId ?? ''}';
    // Two loops PATCHing one upload would fight over the offset (409s, or
    // interleaved writes), so a file being sent can't be started again.
    if (!_activeUploads.add(key)) {
      throw StateError('This file is already uploading.');
    }
    try {
      return await _uploadMedia(key, length, file, title, category, contentType, onProgress, replaceItemId);
    } finally {
      _activeUploads.remove(key);
    }
  }

  Future<({String mediaItemId, String url})> _uploadMedia(
    String key,
    int length,
    XFile file,
    String title,
    String? category,
    String? contentType,
    void Function(double progress)? onProgress,
    String? replaceItemId,
  ) async {
    _PendingUpload? pending = _pendingUploads[key];
    if (pending == null) {
      // Replacing uploads straight into the existing item: same row, title
      // and schedule slots (server/api swaps the file when it finishes).
      final String mediaItemId =
          replaceItemId ??
          await createMediaItem(
            title: title,
            category: category,
            contentType: contentType,
          );
      final String uploadUrl = await _createUpload(
        mediaItemId: mediaItemId,
        fileName: file.name,
        mimeType: file.mimeType ?? _mimeFromName(file.name),
        length: length,
      );
      pending = _PendingUpload(mediaItemId, uploadUrl);
      _pendingUploads[key] = pending;
    }

    int offset = 0;
    // Ask the server where to continue: at the start (this may be a resume)
    // and after every failure. That query can fail too, so it's inside the
    // same retry handling.
    bool resync = true;
    int failures = 0;
    while (resync || offset < length) {
      try {
        if (resync) {
          offset = await _serverOffset(pending.uploadUrl);
          resync = false;
          onProgress?.call(offset / length);
          continue;
        }
        final int end = (offset + _chunkSizeBytes).clamp(0, length);
        final Uint8List chunk = await _readRange(file, offset, end);
        offset = await _patchChunk(uploadUrl: pending.uploadUrl, offset: offset, chunk: chunk);
        onProgress?.call(offset / length);
        failures = 0;
      } on DioException catch (error) {
        final int? status = error.response?.statusCode;
        if (status == 401 || status == 403) rethrow;
        if (status == 404 || status == 410) {
          // The server no longer has this upload; a retry must start fresh.
          _pendingUploads.remove(key);
          rethrow;
        }
        failures += 1;
        if (failures > _maxConsecutiveFailures) rethrow;
        // 409 = our offset was stale while the server is up (e.g. Cloudflare
        // replayed a buffered chunk after an API restart): re-read it now.
        if (status != 409) {
          await Future<void>.delayed(Duration(seconds: (1 << failures).clamp(2, 15)));
        }
        resync = true;
      }
    }
    _pendingUploads.remove(key);

    final response = await _dio.get<Map<String, dynamic>>('$_baseUrl/api/media/${pending.mediaItemId}');
    final String filePath = response.data!['file_path'] as String;
    return (mediaItemId: pending.mediaItemId, url: '$_baseUrl/$filePath');
  }

  /// How many bytes the server already holds for this upload (tus HEAD).
  Future<int> _serverOffset(String uploadUrl) async {
    final response = await _dio.head<void>(
      uploadUrl,
      options: Options(
        headers: {..._authHeaders, 'Tus-Resumable': _tusResumableVersion},
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    return int.parse(response.headers.value('upload-offset') ?? '0');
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
        // A 2 MB chunk at ~0.5 Mbit/s takes ~35s; the margin covers worse
        // links without letting a dead connection hang forever.
        sendTimeout: const Duration(minutes: 5),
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
    r'/files/([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})(?:-\d+)?\.[A-Za-z0-9]+$',
  );

  /// The media item behind one of this server's file URLs (what a sermon
  /// stores), or null for anything else.
  String? mediaItemIdFromUrl(String? url) {
    if (url == null || !Env.isMediaServerConfigured || !url.startsWith(_baseUrl)) return null;
    return _fileUrlId.firstMatch(url)?.group(1);
  }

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
    // The item's current file: a replaced file has a new name, so the URL the
    // sermon stored may no longer exist.
    final String? filePath = response.data!['file_path'] as String?;
    return HostedPlayback(
      url: filePath == null ? url : '$_baseUrl/$filePath',
      preparing: status == 'pending' || status == 'processing',
    );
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

  /// Rename, describe, move an item to another type, or switch the radio's
  /// speech cleanup for it.
  Future<void> updateMediaItem(
    String id, {
    String? title,
    String? description,
    String? contentType,
    bool? speechCleanup,
  }) async {
    await _dio.patch<void>(
      '$_baseUrl/api/media/$id',
      data: {'title': ?title, 'description': ?description, 'contentType': ?contentType, 'speechCleanup': ?speechCleanup},
      options: Options(headers: _authHeaders),
    );
  }

  Future<MediaUsage> mediaUsage(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('$_baseUrl/api/media/$id/usage');
    return MediaUsage.fromJson(response.data!);
  }

  /// Deletes the item, its file, and every schedule entry or queued play using it.
  Future<void> deleteMediaItem(String id) async {
    await _dio.delete<void>('$_baseUrl/api/media/$id', options: Options(headers: _authHeaders));
  }

  /// Sets the play order of [ids] (radio rotation, TV filler, jingles).
  Future<void> setMediaOrder(List<String> ids) async {
    await _dio.put<void>('$_baseUrl/api/media/order', data: {'ids': ids}, options: Options(headers: _authHeaders));
  }

  Future<List<RadioQueueEntry>> listRadioQueue() async {
    final response = await _dio.get<List<dynamic>>('$_baseUrl/api/radio/queue');
    return response.data!.map((json) => RadioQueueEntry.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<void> queueRadioTrack(String mediaItemId) async {
    await _dio.post<void>(
      '$_baseUrl/api/radio/queue',
      data: {'mediaItemId': mediaItemId},
      options: Options(headers: _authHeaders),
    );
  }

  Future<void> removeQueuedRadioTrack(String queueId) async {
    await _dio.delete<void>('$_baseUrl/api/radio/queue/$queueId', options: Options(headers: _authHeaders));
  }

  Future<void> setRadioQueueOrder(List<String> queueIds) async {
    await _dio.put<void>(
      '$_baseUrl/api/radio/queue/order',
      data: {'ids': queueIds},
      options: Options(headers: _authHeaders),
    );
  }

  /// The cartwall: whether something is live (jingles only play over a live
  /// broadcast) and which jingle is playing, if any.
  Future<({bool live, String? playing})> getRadioCart() async {
    final response = await _dio.get<Map<String, dynamic>>('$_baseUrl/api/radio/cart');
    final Map<String, dynamic> data = response.data!;
    return (live: (data['live'] as bool?) ?? false, playing: data['playing'] as String?);
  }

  /// Plays the jingle [mediaItemId] over the live broadcast, at once.
  Future<void> fireJingle(String mediaItemId) async {
    await _dio.post<void>(
      '$_baseUrl/api/radio/cart',
      data: {'mediaItemId': mediaItemId},
      options: Options(headers: _authHeaders),
    );
  }

  Future<void> stopJingle() async {
    await _dio.post<void>('$_baseUrl/api/radio/cart/stop', options: Options(headers: _authHeaders));
  }

  Future<List<RadioScheduleEntry>> listRadioSchedule() async {
    final response = await _dio.get<List<dynamic>>('$_baseUrl/api/radio/schedule');
    return response.data!
        .map((json) => RadioScheduleEntry.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// A recorded entry plays [mediaItemId]; a live one ([isLive]) marks when a
  /// presenter or the service is expected, for [durationMinutes]. Exactly one
  /// of [dayOfWeek] (weekly, 0 = Sunday) or [airDate] (`YYYY-MM-DD`).
  Future<RadioScheduleEntry> createRadioScheduleEntry({
    required String title,
    required bool isLive,
    required String startTime,
    String? description,
    String? mediaItemId,
    int? durationMinutes,
    int? dayOfWeek,
    String? airDate,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_baseUrl/api/radio/schedule',
      data: {
        'title': title,
        'isLive': isLive,
        'startTime': startTime,
        'description': ?description,
        'mediaItemId': ?mediaItemId,
        'durationMinutes': ?durationMinutes,
        'dayOfWeek': ?dayOfWeek,
        'airDate': ?airDate,
      },
      options: Options(headers: _authHeaders),
    );
    return RadioScheduleEntry.fromJson(response.data!);
  }

  Future<void> deleteRadioScheduleEntry(String id) async {
    await _dio.delete<void>(
      '$_baseUrl/api/radio/schedule/$id',
      options: Options(headers: _authHeaders),
    );
  }

  Future<RadioNow> getRadioNow() async {
    final response = await _dio.get<Map<String, dynamic>>('$_baseUrl/api/radio/now');
    return RadioNow.fromJson(response.data!);
  }

  /// While on, the radio carries the Studio's sound whenever the Studio is live.
  Future<void> setRadioFollowStudio({required bool followStudio}) async {
    await _dio.put<void>(
      '$_baseUrl/api/radio/settings',
      data: {'followStudio': followStudio},
      options: Options(headers: _authHeaders),
    );
  }

  /// A freshly signed RTMP publish URL for the live mixer, plus the public HLS
  /// URL viewers watch. Signatures are short-lived, so this is fetched on every
  /// (re)connect, never cached.
  ///
  /// `wsUrl` carries the same signature for publishing over a WebSocket through
  /// the API's public host, for when the relay's RTMP port isn't reachable
  /// (any network other than the server's own). Null on older servers.
  Future<({String rtmpUrl, String? wsUrl, String hlsUrl})> requestLivePublishUrl({String streamKey = 'main'}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_baseUrl/api/live/publish-url',
      data: {'streamKey': streamKey},
      options: Options(headers: _authHeaders),
    );
    final data = response.data!;
    return (
      rtmpUrl: data['rtmpUrl'] as String,
      wsUrl: data['wsUrl'] as String?,
      hlsUrl: data['hlsUrl'] as String,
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

class _PendingUpload {
  _PendingUpload(this.mediaItemId, this.uploadUrl);

  final String mediaItemId;
  final String uploadUrl;
}
