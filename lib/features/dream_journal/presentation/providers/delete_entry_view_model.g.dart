// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_entry_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A member's delete action on one of their own entries. Family-keyed
/// by `entryId`, mirroring `WallPostModerationViewModel`'s shape.

@ProviderFor(DeleteEntryViewModel)
final deleteEntryViewModelProvider = DeleteEntryViewModelFamily._();

/// A member's delete action on one of their own entries. Family-keyed
/// by `entryId`, mirroring `WallPostModerationViewModel`'s shape.
final class DeleteEntryViewModelProvider
    extends $NotifierProvider<DeleteEntryViewModel, AsyncValue<void>> {
  /// A member's delete action on one of their own entries. Family-keyed
  /// by `entryId`, mirroring `WallPostModerationViewModel`'s shape.
  DeleteEntryViewModelProvider._({
    required DeleteEntryViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'deleteEntryViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$deleteEntryViewModelHash();

  @override
  String toString() {
    return r'deleteEntryViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeleteEntryViewModel create() => DeleteEntryViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeleteEntryViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deleteEntryViewModelHash() =>
    r'5bf1b971a24b95958e1f43afa2030f5a874ba57e';

/// A member's delete action on one of their own entries. Family-keyed
/// by `entryId`, mirroring `WallPostModerationViewModel`'s shape.

final class DeleteEntryViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          DeleteEntryViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  DeleteEntryViewModelFamily._()
    : super(
        retry: null,
        name: r'deleteEntryViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A member's delete action on one of their own entries. Family-keyed
  /// by `entryId`, mirroring `WallPostModerationViewModel`'s shape.

  DeleteEntryViewModelProvider call(String entryId) =>
      DeleteEntryViewModelProvider._(argument: entryId, from: this);

  @override
  String toString() => r'deleteEntryViewModelProvider';
}

/// A member's delete action on one of their own entries. Family-keyed
/// by `entryId`, mirroring `WallPostModerationViewModel`'s shape.

abstract class _$DeleteEntryViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get entryId => _$args;

  AsyncValue<void> build(String entryId);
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
    element.handleCreate(ref, () => build(_$args));
  }
}
