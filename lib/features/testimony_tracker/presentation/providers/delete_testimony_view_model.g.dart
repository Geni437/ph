// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_testimony_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One delete action, two callers: a member deleting their own
/// testimony, or an admin moderating/rejecting a public one — RLS
/// alone decides which succeeds. Family-keyed by `testimonyId`,
/// mirroring `WallPostModerationViewModel`'s shape. Every list this
/// deletion could plausibly affect is invalidated on success, since
/// which one is currently on screen depends on which caller acted.

@ProviderFor(DeleteTestimonyViewModel)
final deleteTestimonyViewModelProvider = DeleteTestimonyViewModelFamily._();

/// One delete action, two callers: a member deleting their own
/// testimony, or an admin moderating/rejecting a public one — RLS
/// alone decides which succeeds. Family-keyed by `testimonyId`,
/// mirroring `WallPostModerationViewModel`'s shape. Every list this
/// deletion could plausibly affect is invalidated on success, since
/// which one is currently on screen depends on which caller acted.
final class DeleteTestimonyViewModelProvider
    extends $NotifierProvider<DeleteTestimonyViewModel, AsyncValue<void>> {
  /// One delete action, two callers: a member deleting their own
  /// testimony, or an admin moderating/rejecting a public one — RLS
  /// alone decides which succeeds. Family-keyed by `testimonyId`,
  /// mirroring `WallPostModerationViewModel`'s shape. Every list this
  /// deletion could plausibly affect is invalidated on success, since
  /// which one is currently on screen depends on which caller acted.
  DeleteTestimonyViewModelProvider._({
    required DeleteTestimonyViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'deleteTestimonyViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$deleteTestimonyViewModelHash();

  @override
  String toString() {
    return r'deleteTestimonyViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeleteTestimonyViewModel create() => DeleteTestimonyViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeleteTestimonyViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deleteTestimonyViewModelHash() =>
    r'b3ee9f1e772b39b60632bb87437e13222f85ba57';

/// One delete action, two callers: a member deleting their own
/// testimony, or an admin moderating/rejecting a public one — RLS
/// alone decides which succeeds. Family-keyed by `testimonyId`,
/// mirroring `WallPostModerationViewModel`'s shape. Every list this
/// deletion could plausibly affect is invalidated on success, since
/// which one is currently on screen depends on which caller acted.

final class DeleteTestimonyViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          DeleteTestimonyViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  DeleteTestimonyViewModelFamily._()
    : super(
        retry: null,
        name: r'deleteTestimonyViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One delete action, two callers: a member deleting their own
  /// testimony, or an admin moderating/rejecting a public one — RLS
  /// alone decides which succeeds. Family-keyed by `testimonyId`,
  /// mirroring `WallPostModerationViewModel`'s shape. Every list this
  /// deletion could plausibly affect is invalidated on success, since
  /// which one is currently on screen depends on which caller acted.

  DeleteTestimonyViewModelProvider call(String testimonyId) =>
      DeleteTestimonyViewModelProvider._(argument: testimonyId, from: this);

  @override
  String toString() => r'deleteTestimonyViewModelProvider';
}

/// One delete action, two callers: a member deleting their own
/// testimony, or an admin moderating/rejecting a public one — RLS
/// alone decides which succeeds. Family-keyed by `testimonyId`,
/// mirroring `WallPostModerationViewModel`'s shape. Every list this
/// deletion could plausibly affect is invalidated on success, since
/// which one is currently on screen depends on which caller acted.

abstract class _$DeleteTestimonyViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get testimonyId => _$args;

  AsyncValue<void> build(String testimonyId);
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
