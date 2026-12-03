import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../live_church/domain/entities/tv_channel.dart';

/// Local copies of library audio for the desk's player and cart (the engine
/// plays files). Each file is downloaded once from the media server's public
/// `/files/` and kept. A replaced file has a new name on the server, so it is
/// fetched again.
class DeskMediaCache {
  DeskMediaCache({
    required this.dio,
    required this.baseUrl,
    required this.dir,
    this.stallTimeout = const Duration(seconds: 20),
  });

  final Dio dio;
  final String baseUrl;
  final Directory dir;

  /// A download that receives nothing for this long fails, so a later try
  /// starts afresh instead of waiting on it.
  final Duration stallTimeout;
  final Map<String, Future<String>> _inFlight = {};

  /// `%LOCALAPPDATA%\Awaken Admin\desk-cache`.
  static Directory defaultDir() {
    final String root = Platform.environment['LOCALAPPDATA'] ?? Directory.systemTemp.path;
    return Directory('$root${Platform.pathSeparator}Awaken Admin${Platform.pathSeparator}desk-cache');
  }

  /// The local path of [item]'s file, downloading it the first time.
  Future<String> pathFor(MediaServerItem item) {
    final String? filePath = item.filePath;
    if (filePath == null || filePath.isEmpty) {
      return Future.error(StateError('"${item.title}" isn\'t uploaded yet'));
    }
    final String name = filePath.split('/').last;
    return _inFlight.putIfAbsent(
      name,
      // A block body: returning remove()'s future would make it wait on itself.
      () => _fetch(filePath, name).whenComplete(() {
        _inFlight.remove(name)?.ignore();
      }),
    );
  }

  Future<String> _fetch(String filePath, String name) async {
    final File file = File('${dir.path}${Platform.pathSeparator}$name');
    if (file.existsSync() && file.lengthSync() > 0) return file.path;
    await dir.create(recursive: true);
    final File part = File('${file.path}.part');
    final String relative = filePath.startsWith('files/') ? filePath : 'files/$filePath';
    try {
      await dio.download(
        '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/$relative',
        part.path,
        options: Options(receiveTimeout: stallTimeout),
      );
      await part.rename(file.path);
    } on Object {
      if (part.existsSync()) await part.delete();
      rethrow;
    }
    return file.path;
  }
}

final Provider<DeskMediaCache> deskMediaCacheProvider = Provider(
  (ref) => DeskMediaCache(
    dio: Dio(BaseOptions(connectTimeout: const Duration(seconds: 15))),
    baseUrl: Env.mediaServerBaseUrl,
    dir: DeskMediaCache.defaultDir(),
  ),
);
