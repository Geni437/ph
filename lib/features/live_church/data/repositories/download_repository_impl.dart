import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/sermon.dart';
import '../../domain/repositories/download_repository.dart';

part 'download_repository_impl.g.dart';

const String _registryPrefsKey = 'kingdom_platform.sermon_downloads';

/// Wraps `dio` (progress-reporting HTTP download) + `path_provider` (local
/// file location) + a `shared_preferences`-backed JSON registry of
/// `sermonId -> local file path`. Deliberately skips the datasource/
/// repository split used everywhere else in this codebase — there's no
/// "remote vs. local mapping" to separate here, the whole operation *is*
/// local-file management.
class DownloadRepositoryImpl implements DownloadRepository {
  DownloadRepositoryImpl({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<Map<String, String>> _readRegistry() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_registryPrefsKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value as String));
  }

  Future<void> _writeRegistry(Map<String, String> registry) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_registryPrefsKey, jsonEncode(registry));
  }

  @override
  Future<String?> getLocalPath(String sermonId) async {
    final registry = await _readRegistry();
    final path = registry[sermonId];
    if (path == null) return null;
    if (!File(path).existsSync()) return null;
    return path;
  }

  @override
  Future<bool> isDownloaded(String sermonId) async =>
      await getLocalPath(sermonId) != null;

  @override
  Future<Result<String>> downloadSermonAudio(
    Sermon sermon, {
    void Function(double progress)? onProgress,
  }) async {
    final String? audioUrl = sermon.audioUrl;
    if (audioUrl == null || audioUrl.isEmpty) {
      return const Result.failure(
        Failure.validation(message: 'This sermon has no audio to download.'),
      );
    }
    try {
      final Directory documentsDir = await getApplicationDocumentsDirectory();
      final Directory downloadsDir = Directory(
        '${documentsDir.path}/sermon_downloads',
      );
      if (!downloadsDir.existsSync()) {
        await downloadsDir.create(recursive: true);
      }
      final String localPath =
          '${downloadsDir.path}/${sermon.id}${_extensionFromUrl(audioUrl)}';

      await _dio.download(
        audioUrl,
        localPath,
        onReceiveProgress: (received, total) {
          if (total > 0) onProgress?.call(received / total);
        },
      );

      final registry = await _readRegistry();
      registry[sermon.id] = localPath;
      await _writeRegistry(registry);

      return Result.success(localPath);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteDownload(String sermonId) async {
    try {
      final registry = await _readRegistry();
      final String? path = registry.remove(sermonId);
      if (path != null) {
        final file = File(path);
        if (file.existsSync()) {
          await file.delete();
        }
      }
      await _writeRegistry(registry);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  String _extensionFromUrl(String url) {
    final path = Uri.tryParse(url)?.path ?? url;
    final int dotIndex = path.lastIndexOf('.');
    if (dotIndex == -1) return '.mp3';
    final String extension = path.substring(dotIndex);
    // Guard against a query-string fragment being mistaken for an
    // extension (e.g. a signed URL with no real file extension).
    return extension.length <= 5 ? extension : '.mp3';
  }
}

@Riverpod(keepAlive: true)
DownloadRepository downloadRepository(Ref ref) => DownloadRepositoryImpl();
