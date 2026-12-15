import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/env.dart';
import '../../domain/entities/hosted_playback.dart';
import '../../domain/entities/radio.dart';
import '../../domain/entities/tv_channel.dart';
import '../media_compressor.dart';
import 'media_upload.dart';

export 'media_upload.dart';

/// Talks to the self-hosted media server (`server/api`) — Phase 1 of the
/// broadcasting plan. A thin, hand-rolled tus-protocol client rather than a
/// pub.dev package: the one available Dart tus client pins an old `http`
/// constraint that risks a dependency conflict, and the protocol itself
/// (create, then PATCH chunks by offset) is small enough to own directly —
/// same "no well-maintained SDK, so write the thin client ourselves"
/// reasoning already used for `google_play_client.ts`/`paypal_client.ts`.
class MediaServerRemoteDataSource {
  MediaServerRemoteDataSource(this._dio, {Duration Function(int failures)? retryDelay, MediaCompressor? compressor})
    : _retryDelay = retryDelay ?? _backoff,
      _compressor = compressor ?? (Platform.isWindows ? GstreamerVideoCompressor() : const NoCompression());

  final Dio _dio;
  final Duration Function(int failures) _retryDelay;
  final MediaCompressor _compressor;

  /// Audio is never compressed: only video gains anything.
  static const Set<String> _audioTypes = {'radio_track', 'jingle'};

  static const int _mb = 1024 * 1024;
  // Chunks start small enough to survive a slow or flaky uplink and grow while
  // each one goes through quickly: fewer round trips on a good connection.
  static const int _minChunkBytes = 1 * _mb;
  static const int _startChunkBytes = 2 * _mb;
  static const int _maxChunkBytes = 16 * _mb;
  static const Duration _growIfFasterThan = Duration(seconds: 15);
  // About three minutes of retrying before an upload is paused.
  static const int _maxConsecutiveFailures = 8;
  static const String _tusResumableVersion = '1.0.0';
  static const String _savedUploadsKey = 'media_server.pending_uploads';

  static Duration _backoff(int failures) => Duration(seconds: (1 << failures).clamp(2, 30));

  int _chunkBytes = _startChunkBytes;

  /// Uploads not finished yet, by media item: what's needed to continue each.
  /// Saved, so a paused upload can be resumed after the app restarts.
  final Map<String, PendingMediaUpload> _pending = {};
  final Map<String, CancelToken> _running = {};
  final Set<String> _deleted = {};
  final Set<String> _starting = {};
  bool _restored = false;

  /// Uploads go one at a time: several at once split the media server's slow
  /// line between them until each chunk times out.
  Future<void> _queueTail = Future<void>.value();

  final ValueNotifier<Map<String, MediaUpload>> _uploads = ValueNotifier(const {});

  /// Every unfinished upload, by media item id.
  ValueListenable<Map<String, MediaUpload>> get uploads => _uploads;

  String get _baseUrl => Env.mediaServerBaseUrl;

  Map<String, String> get _authHeaders =>
      Env.mediaServerAdminToken.isEmpty ? const {} : {'Authorization': 'Bearer ${Env.mediaServerAdminToken}'};

  /// Creates the `media_items` row (`status: processing`) and returns its id.
  Future<String> createMediaItem({
    required String title,
    String? description,
    String? category,
    String? contentType,
    String? sectionId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_baseUrl/api/media',
      data: {
        'title': title,
        if (description != null && description.isNotEmpty) 'description': description,
        if (category != null && category.isNotEmpty) 'category': category,
        if (contentType != null && contentType.isNotEmpty) 'contentType': contentType,
        'sectionId': ?sectionId,
      },
      options: Options(headers: _authHeaders),
    );
    return response.data!['id'] as String;
  }

  /// Creates the media item and uploads [file] to it via tus. Uploads wait
  /// their turn (one at a time), and resume instead of restarting: a failed
  /// chunk is retried from the server's offset (HEAD) with backoff, and if the
  /// connection keeps failing the upload is paused ([MediaUploadPaused]) and
  /// kept, for [resumeUpload] or for picking the same file again, also after
  /// the app restarts. Restarting from zero as a new item on a slow link
  /// wasted the uplink and left an orphan row per attempt.
  /// Returns the item id and its public file URL. [onProgress] is 0.0-1.0.
  Future<({String mediaItemId, String url})> uploadMedia({
    required XFile file,
    required String title,
    String? category,
    String? contentType,
    void Function(double progress)? onProgress,
    String? replaceItemId,
    String? sectionId,
  }) async {
    // Its place in the queue is the order it was asked for in.
    final _Turn turn = _takeTurn();
    try {
      return await _uploadMedia(file, title, category, contentType, onProgress, replaceItemId, sectionId, turn);
    } finally {
      turn.release();
    }
  }

  Future<({String mediaItemId, String url})> _uploadMedia(
    XFile file,
    String title,
    String? category,
    String? contentType,
    void Function(double progress)? onProgress,
    String? replaceItemId,
    String? sectionId,
    _Turn turn,
  ) async {
    await restorePausedUploads();
    final int length = await file.length();
    final String key = '${file.path}|$length|${replaceItemId ?? ''}';
    final PendingMediaUpload? pending = _pending.values.where((p) => p.key == key).firstOrNull;
    if (pending != null) {
      _checkNotRunning(pending.mediaItemId);
      return _run(pending, onProgress, turn);
    }
    // Two loops PATCHing one upload would fight over the offset (409s, or
    // interleaved writes), so a file being sent can't be started again.
    if (!_starting.add(key)) throw StateError('This file is already uploading.');
    try {
      return await _run(
        await _start(file, length, title, category, contentType, replaceItemId, sectionId, turn),
        onProgress,
        turn,
      );
    } finally {
      _starting.remove(key);
    }
  }

  /// Creates the item (or reads the one being replaced), then, once it is
  /// this upload's turn, compresses a video if that saves anything and opens
  /// the tus upload for whatever is to be sent.
  Future<PendingMediaUpload> _start(
    XFile file,
    int length,
    String title,
    String? category,
    String? contentType,
    String? replaceItemId,
    String? sectionId,
    _Turn turn,
  ) async {
    // Replacing uploads straight into the existing item: same row, title
    // and schedule slots (server/api swaps the file when it finishes).
    final Map<String, dynamic>? replaced = replaceItemId == null ? null : await _getItem(replaceItemId);
    if (replaceItemId != null && replaced == null) throw MediaUploadCancelled();
    final String mediaItemId =
        replaceItemId ??
        await createMediaItem(title: title, category: category, contentType: contentType, sectionId: sectionId);
    final String type = (replaced?['content_type'] as String?) ?? contentType ?? 'sermon';
    _set(MediaUpload(mediaItemId: mediaItemId, title: title, phase: MediaUploadPhase.waiting));
    final CancelToken cancel = CancelToken();
    _running[mediaItemId] = cancel;
    XFile? smaller;
    try {
      await turn.ready;
      if (_deleted.contains(mediaItemId)) throw MediaUploadCancelled();
      if (!_audioTypes.contains(type)) {
        _set(_uploads.value[mediaItemId]!.copyWith(phase: MediaUploadPhase.compressing));
        try {
          smaller = await _compressor.compress(
            file,
            name: mediaItemId,
            onProgress: (p) {
              if (_uploads.value.containsKey(mediaItemId)) _set(_uploads.value[mediaItemId]!.copyWith(progress: p));
            },
            cancelled: cancel.whenCancel,
          );
        } on Object {
          smaller = null; // the original goes instead
        }
        if (_deleted.contains(mediaItemId)) throw MediaUploadCancelled();
        _set(_uploads.value[mediaItemId]!.copyWith(phase: MediaUploadPhase.waiting, progress: 0));
      }
      final XFile send = smaller ?? file;
      final int sendLength = smaller == null ? length : await smaller.length();
      final String mimeType = smaller?.mimeType ?? file.mimeType ?? _mimeFromName(file.name);
      final String sendName = smaller == null ? file.name : file.name.replaceFirst(RegExp(r'\.[^.]+$'), '.mp4');
      final PendingMediaUpload pending = PendingMediaUpload(
        mediaItemId: mediaItemId,
        uploadUrl: await _createUpload(
          mediaItemId: mediaItemId,
          fileName: sendName,
          mimeType: mimeType,
          length: sendLength,
        ),
        path: send.path,
        name: sendName,
        mimeType: mimeType,
        length: sendLength,
        title: title,
        replacing: replaceItemId != null,
        previousFilePath: replaced?['file_path'] as String?,
        sourcePath: smaller == null ? null : file.path,
        sourceLength: smaller == null ? null : length,
      );
      _pending[mediaItemId] = pending;
      await _save();
      return pending;
    } on Object {
      if (smaller != null) await _deleteCopy(smaller.path);
      if (_uploads.value.containsKey(mediaItemId)) {
        _uploads.value = {..._uploads.value}..remove(mediaItemId);
      }
      rethrow;
    } finally {
      _running.remove(mediaItemId);
    }
  }

  void _checkNotRunning(String mediaItemId) {
    final MediaUploadPhase? phase = _uploads.value[mediaItemId]?.phase;
    if (phase != null && phase != MediaUploadPhase.paused) throw StateError('This file is already uploading.');
  }

  Future<void> _deleteCopy(String path) async {
    try {
      await File(path).delete();
    } on Object {
      // Already gone, or the next start's leftover sweep gets it.
    }
  }

  /// Continues a paused upload from where it got to.
  Future<({String mediaItemId, String url})> resumeUpload(
    String mediaItemId, {
    void Function(double progress)? onProgress,
  }) async {
    await restorePausedUploads();
    final PendingMediaUpload? pending = _pending[mediaItemId];
    if (pending == null) throw StateError('There is no paused upload for this item.');
    _checkNotRunning(mediaItemId);
    final _Turn turn = _takeTurn();
    try {
      return await _run(pending, onProgress, turn);
    } finally {
      turn.release();
    }
  }

  _Turn _takeTurn() {
    final _Turn turn = _Turn(_queueTail);
    _queueTail = turn._done.future;
    return turn;
  }

  /// Lists the uploads a previous run of the app left unfinished as paused
  /// (those whose file is still there and unchanged).
  Future<void> restorePausedUploads() async {
    if (_restored) return;
    _restored = true;
    final List<String> saved;
    try {
      saved = (await SharedPreferences.getInstance()).getStringList(_savedUploadsKey) ?? const [];
    } on Object {
      return;
    }
    for (final String json in saved) {
      try {
        final PendingMediaUpload pending = PendingMediaUpload.fromJson(jsonDecode(json) as Map<String, dynamic>);
        if (_pending.containsKey(pending.mediaItemId) || _deleted.contains(pending.mediaItemId)) continue;
        if (!await XFile(pending.path).length().then((l) => l == pending.length, onError: (_) => false)) continue;
        _pending[pending.mediaItemId] = pending;
        _set(MediaUpload(mediaItemId: pending.mediaItemId, title: pending.title, phase: MediaUploadPhase.paused));
      } on Object {
        // A damaged entry: drop it.
      }
    }
    await _save();
    await _compressor
        .removeLeftovers({
          for (final p in _pending.values)
            if (p.sourcePath != null) p.path,
        })
        .catchError((Object _) {});
  }

  Future<({String mediaItemId, String url})> _run(
    PendingMediaUpload pending,
    void Function(double progress)? onProgress,
    _Turn turn,
  ) async {
    final String id = pending.mediaItemId;
    final double progress = _uploads.value[id]?.progress ?? 0;
    _set(MediaUpload(mediaItemId: id, title: pending.title, phase: MediaUploadPhase.waiting, progress: progress));
    final CancelToken cancel = CancelToken();
    _running[id] = cancel;
    try {
      await turn.ready;
      if (_deleted.contains(id)) throw MediaUploadCancelled();
      _set(_uploads.value[id]!.copyWith(phase: MediaUploadPhase.sending));
      final result = await _send(pending, cancel, (p) {
        if (_uploads.value.containsKey(id)) _set(_uploads.value[id]!.copyWith(progress: p));
        onProgress?.call(p);
      });
      await _forget(id);
      return result;
    } on MediaUploadCancelled {
      await _forget(id);
      rethrow;
    } on Object catch (error) {
      if (cancel.isCancelled || _deleted.contains(id)) {
        await _forget(id);
        throw MediaUploadCancelled();
      }
      if (_uploads.value.containsKey(id)) _set(_uploads.value[id]!.copyWith(phase: MediaUploadPhase.paused));
      throw MediaUploadPaused(id, error);
    } finally {
      _running.remove(id);
    }
  }

  Future<({String mediaItemId, String url})> _send(
    PendingMediaUpload pending,
    CancelToken cancel,
    void Function(double progress) onProgress,
  ) async {
    final int length = pending.length;
    final XFile file = XFile(pending.path);
    int offset = 0;
    // Ask the server where to continue: at the start (this may be a resume)
    // and after every failure. That query can fail too, so it's inside the
    // same retry handling.
    bool resync = true;
    int failures = 0;
    while (resync || offset < length) {
      if (_deleted.contains(pending.mediaItemId)) throw MediaUploadCancelled();
      try {
        if (resync) {
          offset = await _serverOffset(pending.uploadUrl, cancel);
          resync = false;
          onProgress(offset / length);
          continue;
        }
        final int end = (offset + _chunkBytes).clamp(0, length);
        final Uint8List chunk = await _readRange(file, offset, end);
        final Stopwatch took = Stopwatch()..start();
        offset = await _patchChunk(uploadUrl: pending.uploadUrl, offset: offset, chunk: chunk, cancel: cancel);
        if (took.elapsed < _growIfFasterThan && chunk.length == _chunkBytes) {
          _chunkBytes = (_chunkBytes * 2).clamp(_minChunkBytes, _maxChunkBytes);
        }
        onProgress(offset / length);
        failures = 0;
      } on DioException catch (error) {
        if (CancelToken.isCancel(error)) throw MediaUploadCancelled();
        final int? status = error.response?.statusCode;
        if (status == 401 || status == 403) rethrow;
        if (status == 404 || status == 410) {
          // The server no longer has this upload: it finished (and its reply
          // was lost), the item was deleted, or it expired.
          final Map<String, dynamic>? item = await _getItem(pending.mediaItemId);
          if (item == null) throw MediaUploadCancelled();
          final String? filePath = item['file_path'] as String?;
          if (item['status'] == 'ready' && filePath != null && filePath != pending.previousFilePath) {
            return (mediaItemId: pending.mediaItemId, url: '$_baseUrl/$filePath');
          }
          failures += 1;
          if (failures > _maxConsecutiveFailures) rethrow;
          // Expired: start the same item's upload afresh.
          pending.uploadUrl = await _createUpload(
            mediaItemId: pending.mediaItemId,
            fileName: pending.name,
            mimeType: pending.mimeType,
            length: length,
          );
          await _save();
          resync = true;
          continue;
        }
        failures += 1;
        _chunkBytes = (_chunkBytes ~/ 2).clamp(_minChunkBytes, _maxChunkBytes);
        if (failures > _maxConsecutiveFailures) rethrow;
        // 409 = our offset was stale while the server is up (e.g. Cloudflare
        // replayed a buffered chunk after an API restart): re-read it now.
        if (status != 409) await Future<void>.delayed(_retryDelay(failures));
        resync = true;
      }
    }

    final Map<String, dynamic>? item = await _getItem(pending.mediaItemId);
    if (item == null) throw MediaUploadCancelled();
    return (mediaItemId: pending.mediaItemId, url: '$_baseUrl/${item['file_path']}');
  }

  void _set(MediaUpload upload) {
    _uploads.value = {..._uploads.value, upload.mediaItemId: upload};
  }

  Future<void> _forget(String mediaItemId) async {
    final PendingMediaUpload? pending = _pending.remove(mediaItemId);
    if (pending?.sourcePath != null) await _deleteCopy(pending!.path);
    if (_uploads.value.containsKey(mediaItemId)) {
      _uploads.value = {..._uploads.value}..remove(mediaItemId);
    }
    await _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_savedUploadsKey, [for (final p in _pending.values) jsonEncode(p.toJson())]);
    } on Object {
      // Not saved: a restart forgets the paused uploads, nothing worse.
    }
  }

  /// The item's row, or null once it has been deleted.
  Future<Map<String, dynamic>?> _getItem(String id) async {
    try {
      return (await _dio.get<Map<String, dynamic>>('$_baseUrl/api/media/$id')).data;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  /// How many bytes the server already holds for this upload (tus HEAD).
  Future<int> _serverOffset(String uploadUrl, CancelToken cancel) async {
    final response = await _dio.head<void>(
      uploadUrl,
      cancelToken: cancel,
      options: Options(
        headers: {..._authHeaders, 'Tus-Resumable': _tusResumableVersion},
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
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
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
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
    required CancelToken cancel,
  }) async {
    final response = await _dio.patch<void>(
      uploadUrl,
      data: Stream.fromIterable([chunk]),
      cancelToken: cancel,
      options: Options(
        headers: {
          ..._authHeaders,
          'Tus-Resumable': _tusResumableVersion,
          'Upload-Offset': offset.toString(),
          'Content-Type': 'application/offset+octet-stream',
          Headers.contentLengthHeader: chunk.length.toString(),
        },
        validateStatus: (status) => status == 204,
        // Sending a 16 MB chunk at ~0.5 Mbit/s takes ~4.5 min. The reply can
        // take a while too: Cloudflare takes the whole chunk before passing it
        // on over the media server's own slow line, so 30 s gave up on chunks
        // that were arriving fine.
        sendTimeout: const Duration(minutes: 10),
        receiveTimeout: Duration(seconds: (chunk.length ~/ (64 * 1024)).clamp(120, 600)),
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
    return response.data!.map((json) => MediaServerItem.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<List<TvScheduleEntry>> listTvSchedule() async {
    final response = await _dio.get<List<dynamic>>('$_baseUrl/api/tv/schedule');
    return response.data!.map((json) => TvScheduleEntry.fromJson(json as Map<String, dynamic>)).toList();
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
    String? sectionId,
    bool? tvFixed,
  }) async {
    await _dio.patch<void>(
      '$_baseUrl/api/media/$id',
      data: {
        'title': ?title,
        'description': ?description,
        'contentType': ?contentType,
        'speechCleanup': ?speechCleanup,
        'sectionId': ?sectionId,
        'tvFixed': ?tvFixed,
      },
      options: Options(headers: _authHeaders),
    );
  }

  /// The TV playlist's sections, in playing order.
  Future<List<TvSection>> fetchTvSections() async {
    final response = await _dio.get<List<dynamic>>('$_baseUrl/api/tv/sections');
    return [for (final Object? s in response.data ?? const []) TvSection.fromJson(s! as Map<String, dynamic>)];
  }

  Future<TvSection> createTvSection(String name) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '$_baseUrl/api/tv/sections',
      data: {'name': name},
      options: Options(headers: _authHeaders),
    );
    return TvSection.fromJson(response.data!);
  }

  Future<void> renameTvSection(String id, String name) async {
    await _dio.patch<void>('$_baseUrl/api/tv/sections/$id', data: {'name': name}, options: Options(headers: _authHeaders));
  }

  Future<void> setTvSectionOrder(List<String> ids) async {
    await _dio.put<void>('$_baseUrl/api/tv/sections/order', data: {'ids': ids}, options: Options(headers: _authHeaders));
  }

  /// Refused (409) while videos still belong to it.
  Future<void> deleteTvSection(String id) async {
    await _dio.delete<void>('$_baseUrl/api/tv/sections/$id', options: Options(headers: _authHeaders));
  }

  /// What the playlist airs on [day] (its local date).
  Future<List<PlaylistBlock>> fetchTvPlan(DateTime day) async {
    final String ymd =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    final response = await _dio.get<Map<String, dynamic>>('$_baseUrl/api/tv/plan', queryParameters: {'day': ymd});
    return PlaylistBlock.listFromCompact(response.data ?? const {});
  }

  Future<MediaUsage> mediaUsage(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('$_baseUrl/api/media/$id/usage');
    return MediaUsage.fromJson(response.data!);
  }

  /// Deletes the item, its file, and every schedule entry or queued play using it.
  /// Deleting an item also stops and forgets its upload, if it has one.
  Future<void> deleteMediaItem(String id) async {
    _deleted.add(id);
    _running[id]?.cancel();
    await _forget(id);
    await _dio.delete<void>('$_baseUrl/api/media/$id', options: Options(headers: _authHeaders));
  }

  /// Sets the play order of [ids] (radio rotation, TV filler, jingles).
  Future<void> setMediaOrder(List<String> ids) async {
    await _dio.put<void>(
      '$_baseUrl/api/media/order',
      data: {'ids': ids},
      options: Options(headers: _authHeaders),
    );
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
    return response.data!.map((json) => RadioScheduleEntry.fromJson(json as Map<String, dynamic>)).toList();
  }

  /// A recorded entry plays [mediaItemId]; a live one ([isLive]) marks when a
  /// presenter or the service is expected, for [durationMinutes]. Exactly one
  /// of [dayOfWeek] (weekly, 0 = Sunday) or [airDate] (`YYYY-MM-DD`).
  /// Moves a TV programme: a new [startTime] (`HH:MM`), and/or a weekday
  /// ([dayOfWeek], 0 = Sunday) or a single date ([airDate], `YYYY-MM-DD`).
  Future<void> moveTvScheduleEntry(String id, {String? startTime, int? dayOfWeek, String? airDate}) async {
    await _dio.patch<void>(
      '$_baseUrl/api/tv/schedule/$id',
      data: {'startTime': ?startTime, 'dayOfWeek': ?dayOfWeek, 'airDate': ?airDate},
      options: Options(headers: _authHeaders),
    );
  }

  /// Moves a radio programme, or resizes a live slot ([durationMinutes]).
  Future<void> moveRadioScheduleEntry(
    String id, {
    String? startTime,
    int? dayOfWeek,
    String? airDate,
    int? durationMinutes,
  }) async {
    await _dio.patch<void>(
      '$_baseUrl/api/radio/schedule/$id',
      data: {'startTime': ?startTime, 'dayOfWeek': ?dayOfWeek, 'airDate': ?airDate, 'durationMinutes': ?durationMinutes},
      options: Options(headers: _authHeaders),
    );
  }

  /// A still of what the TV channel is airing, refreshed by the server every few seconds.
  String get tvSnapshotUrl => '$_baseUrl/api/tv/snapshot.jpg';

  /// A picture from inside an uploaded video (none for audio).
  String thumbnailUrl(String mediaItemId) => '$_baseUrl/api/media/$mediaItemId/thumbnail.jpg';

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
    return metadata.entries.map((entry) => '${entry.key} ${base64.encode(utf8.encode(entry.value))}').join(',');
  }
}

/// A place in the upload queue: [ready] once every upload asked for before it
/// is done; [release] lets the next one go.
class _Turn {
  _Turn(this.ready);

  final Future<void> ready;
  final Completer<void> _done = Completer<void>();

  void release() {
    if (!_done.isCompleted) _done.complete();
  }
}
