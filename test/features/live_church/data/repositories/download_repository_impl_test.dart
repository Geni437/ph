import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/download_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/sermon.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_live_church_repository.dart';

class MockDio extends Mock implements Dio {}

/// Redirects the plugin's real platform channel to a temp directory —
/// exercises the registry logic against real file I/O without touching a
/// real device, per the phase plan's testing notes.
class FakePathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  FakePathProviderPlatform(this._path);

  final String _path;

  @override
  Future<String?> getApplicationDocumentsPath() async => _path;
}

void main() {
  late Directory tempDir;
  late MockDio mockDio;
  late DownloadRepositoryImpl repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('download_repo_test');
    PathProviderPlatform.instance = FakePathProviderPlatform(tempDir.path);
    mockDio = MockDio();
    repository = DownloadRepositoryImpl(dio: mockDio);
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('isDownloaded is false for a sermon never downloaded', () async {
    expect(await repository.isDownloaded(testSermon.id), isFalse);
    expect(await repository.getLocalPath(testSermon.id), isNull);
  });

  test(
    'downloadSermonAudio fails with a validation Failure when the sermon '
    'has no audioUrl',
    () async {
      final Sermon watchOnlySermon = Sermon(
        id: 's-video-only',
        title: 'Video Only Sermon',
        publishedAt: DateTime(2026),
        videoUrl: 'dQw4w9WgXcQ',
      );

      final result = await repository.downloadSermonAudio(watchOnlySermon);
      expect(result.failureOrNull, isA<ValidationFailure>());
    },
  );

  test(
    'downloadSermonAudio writes the file and registers it, reflected by '
    'isDownloaded/getLocalPath',
    () async {
      when(
        () => mockDio.download(
          any<String>(),
          any<String>(),
          onReceiveProgress: any(named: 'onReceiveProgress'),
        ),
      ).thenAnswer((invocation) async {
        final String savePath = invocation.positionalArguments[1] as String;
        await File(savePath).writeAsBytes([1, 2, 3]);
        final onProgress =
            invocation.namedArguments[#onReceiveProgress]
                as void Function(int, int)?;
        onProgress?.call(3, 3);
        return Response(
          requestOptions: RequestOptions(path: testSermon.audioUrl!),
        );
      });

      final progressUpdates = <double>[];
      final result = await repository.downloadSermonAudio(
        testSermon,
        onProgress: progressUpdates.add,
      );

      expect(result.isSuccess, isTrue);
      expect(progressUpdates, contains(1.0));
      expect(await repository.isDownloaded(testSermon.id), isTrue);
      final String? localPath = await repository.getLocalPath(testSermon.id);
      expect(localPath, isNotNull);
      expect(File(localPath!).existsSync(), isTrue);
    },
  );

  test('deleteDownload removes the file and the registry entry', () async {
    when(
      () => mockDio.download(
        any<String>(),
        any<String>(),
        onReceiveProgress: any(named: 'onReceiveProgress'),
      ),
    ).thenAnswer((invocation) async {
      final String savePath = invocation.positionalArguments[1] as String;
      await File(savePath).writeAsBytes([1, 2, 3]);
      return Response(
        requestOptions: RequestOptions(path: testSermon.audioUrl!),
      );
    });
    await repository.downloadSermonAudio(testSermon);
    expect(await repository.isDownloaded(testSermon.id), isTrue);

    final result = await repository.deleteDownload(testSermon.id);

    expect(result.isSuccess, isTrue);
    expect(await repository.isDownloaded(testSermon.id), isFalse);
    expect(await repository.getLocalPath(testSermon.id), isNull);
  });
}
