// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bookmarked_sermons_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bookmarkedSermons)
final bookmarkedSermonsProvider = BookmarkedSermonsProvider._();

final class BookmarkedSermonsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Sermon>>,
          List<Sermon>,
          FutureOr<List<Sermon>>
        >
    with $FutureModifier<List<Sermon>>, $FutureProvider<List<Sermon>> {
  BookmarkedSermonsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookmarkedSermonsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookmarkedSermonsHash();

  @$internal
  @override
  $FutureProviderElement<List<Sermon>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Sermon>> create(Ref ref) {
    return bookmarkedSermons(ref);
  }
}

String _$bookmarkedSermonsHash() => r'c9b25c5abd0a377a291be26c792665a9f49281a0';

/// Imperative add/remove, driving `BookmarkButton`. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `LoginViewModel`.

@ProviderFor(BookmarkToggle)
final bookmarkToggleProvider = BookmarkToggleProvider._();

/// Imperative add/remove, driving `BookmarkButton`. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `LoginViewModel`.
final class BookmarkToggleProvider
    extends $NotifierProvider<BookmarkToggle, AsyncValue<void>> {
  /// Imperative add/remove, driving `BookmarkButton`. Same
  /// `AsyncValue<void>`-as-in-flight-signal shape as `LoginViewModel`.
  BookmarkToggleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookmarkToggleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookmarkToggleHash();

  @$internal
  @override
  BookmarkToggle create() => BookmarkToggle();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$bookmarkToggleHash() => r'7ec705a98636ee463116b47f2526c2793e2206b5';

/// Imperative add/remove, driving `BookmarkButton`. Same
/// `AsyncValue<void>`-as-in-flight-signal shape as `LoginViewModel`.

abstract class _$BookmarkToggle extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
