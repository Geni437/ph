import 'package:freezed_annotation/freezed_annotation.dart';

part 'download_state.freezed.dart';

@freezed
sealed class DownloadState with _$DownloadState {
  const factory DownloadState.notDownloaded() = DownloadStateNotDownloaded;

  const factory DownloadState.downloading(double progress) =
      DownloadStateDownloading;

  const factory DownloadState.downloaded(String localPath) =
      DownloadStateDownloaded;
}
