// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verse_highlight_sync_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Wires `SyncWorker` to `isOnlineProvider`'s false→true transition,
/// registered for `verse_highlight` outbox rows — the concrete example
/// of the write-side outbox pattern (see `VerseHighlightRepositoryImpl`
/// for where a failed-while-offline write gets queued in the first
/// place). `keepAlive` so it's listening for the whole app session, not
/// just while a highlight-related screen happens to be mounted.

@ProviderFor(VerseHighlightSync)
final verseHighlightSyncProvider = VerseHighlightSyncProvider._();

/// Wires `SyncWorker` to `isOnlineProvider`'s false→true transition,
/// registered for `verse_highlight` outbox rows — the concrete example
/// of the write-side outbox pattern (see `VerseHighlightRepositoryImpl`
/// for where a failed-while-offline write gets queued in the first
/// place). `keepAlive` so it's listening for the whole app session, not
/// just while a highlight-related screen happens to be mounted.
final class VerseHighlightSyncProvider
    extends $NotifierProvider<VerseHighlightSync, void> {
  /// Wires `SyncWorker` to `isOnlineProvider`'s false→true transition,
  /// registered for `verse_highlight` outbox rows — the concrete example
  /// of the write-side outbox pattern (see `VerseHighlightRepositoryImpl`
  /// for where a failed-while-offline write gets queued in the first
  /// place). `keepAlive` so it's listening for the whole app session, not
  /// just while a highlight-related screen happens to be mounted.
  VerseHighlightSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'verseHighlightSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$verseHighlightSyncHash();

  @$internal
  @override
  VerseHighlightSync create() => VerseHighlightSync();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$verseHighlightSyncHash() =>
    r'424bd7823e163ba5421fbf844a562ce8df0fbb2e';

/// Wires `SyncWorker` to `isOnlineProvider`'s false→true transition,
/// registered for `verse_highlight` outbox rows — the concrete example
/// of the write-side outbox pattern (see `VerseHighlightRepositoryImpl`
/// for where a failed-while-offline write gets queued in the first
/// place). `keepAlive` so it's listening for the whole app session, not
/// just while a highlight-related screen happens to be mounted.

abstract class _$VerseHighlightSync extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
