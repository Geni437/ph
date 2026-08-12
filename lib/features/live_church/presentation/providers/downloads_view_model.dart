import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/download_repository_impl.dart';
import '../../domain/entities/download_state.dart';
import '../../domain/entities/sermon.dart';

part 'downloads_view_model.g.dart';

/// Per-sermon download state, backing `DownloadButton`. Family-keyed by
/// `sermonId` and autodispose — only needed while a download button for
/// that sermon is actually on screen.
@riverpod
class DownloadsViewModel extends _$DownloadsViewModel {
  @override
  Future<DownloadState> build(String sermonId) async {
    final repository = ref.watch(downloadRepositoryProvider);
    final localPath = await repository.getLocalPath(sermonId);
    return localPath == null
        ? const DownloadState.notDownloaded()
        : DownloadState.downloaded(localPath);
  }

  Future<void> download(Sermon sermon) async {
    state = const AsyncData(DownloadState.downloading(0));
    final repository = ref.read(downloadRepositoryProvider);
    final result = await repository.downloadSermonAudio(
      sermon,
      onProgress: (progress) {
        state = AsyncData(DownloadState.downloading(progress));
      },
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (localPath) => AsyncData(DownloadState.downloaded(localPath)),
    );
  }

  Future<void> remove() async {
    final repository = ref.read(downloadRepositoryProvider);
    final result = await repository.deleteDownload(sermonId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(DownloadState.notDownloaded()),
    );
  }
}
