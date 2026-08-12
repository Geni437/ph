// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'downloads_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Per-sermon download state, backing `DownloadButton`. Family-keyed by
/// `sermonId` and autodispose — only needed while a download button for
/// that sermon is actually on screen.

@ProviderFor(DownloadsViewModel)
final downloadsViewModelProvider = DownloadsViewModelFamily._();

/// Per-sermon download state, backing `DownloadButton`. Family-keyed by
/// `sermonId` and autodispose — only needed while a download button for
/// that sermon is actually on screen.
final class DownloadsViewModelProvider
    extends $AsyncNotifierProvider<DownloadsViewModel, DownloadState> {
  /// Per-sermon download state, backing `DownloadButton`. Family-keyed by
  /// `sermonId` and autodispose — only needed while a download button for
  /// that sermon is actually on screen.
  DownloadsViewModelProvider._({
    required DownloadsViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'downloadsViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$downloadsViewModelHash();

  @override
  String toString() {
    return r'downloadsViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DownloadsViewModel create() => DownloadsViewModel();

  @override
  bool operator ==(Object other) {
    return other is DownloadsViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$downloadsViewModelHash() =>
    r'b521e432fc3c1b8e71087b85ad1a1356e0602380';

/// Per-sermon download state, backing `DownloadButton`. Family-keyed by
/// `sermonId` and autodispose — only needed while a download button for
/// that sermon is actually on screen.

final class DownloadsViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          DownloadsViewModel,
          AsyncValue<DownloadState>,
          DownloadState,
          FutureOr<DownloadState>,
          String
        > {
  DownloadsViewModelFamily._()
    : super(
        retry: null,
        name: r'downloadsViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Per-sermon download state, backing `DownloadButton`. Family-keyed by
  /// `sermonId` and autodispose — only needed while a download button for
  /// that sermon is actually on screen.

  DownloadsViewModelProvider call(String sermonId) =>
      DownloadsViewModelProvider._(argument: sermonId, from: this);

  @override
  String toString() => r'downloadsViewModelProvider';
}

/// Per-sermon download state, backing `DownloadButton`. Family-keyed by
/// `sermonId` and autodispose — only needed while a download button for
/// that sermon is actually on screen.

abstract class _$DownloadsViewModel extends $AsyncNotifier<DownloadState> {
  late final _$args = ref.$arg as String;
  String get sermonId => _$args;

  FutureOr<DownloadState> build(String sermonId);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<DownloadState>, DownloadState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<DownloadState>, DownloadState>,
              AsyncValue<DownloadState>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args));
  }
}
