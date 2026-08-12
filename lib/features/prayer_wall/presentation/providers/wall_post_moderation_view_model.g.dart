// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wall_post_moderation_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// An admin's delete action on one post. Family-keyed by `postId`,
/// mirroring `MembershipDecisionViewModel.remove()`'s shape.

@ProviderFor(WallPostModerationViewModel)
final wallPostModerationViewModelProvider =
    WallPostModerationViewModelFamily._();

/// An admin's delete action on one post. Family-keyed by `postId`,
/// mirroring `MembershipDecisionViewModel.remove()`'s shape.
final class WallPostModerationViewModelProvider
    extends $NotifierProvider<WallPostModerationViewModel, AsyncValue<void>> {
  /// An admin's delete action on one post. Family-keyed by `postId`,
  /// mirroring `MembershipDecisionViewModel.remove()`'s shape.
  WallPostModerationViewModelProvider._({
    required WallPostModerationViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'wallPostModerationViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$wallPostModerationViewModelHash();

  @override
  String toString() {
    return r'wallPostModerationViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  WallPostModerationViewModel create() => WallPostModerationViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WallPostModerationViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$wallPostModerationViewModelHash() =>
    r'b8d1f6aba658d8db3960c161d3b9b3e5d8200343';

/// An admin's delete action on one post. Family-keyed by `postId`,
/// mirroring `MembershipDecisionViewModel.remove()`'s shape.

final class WallPostModerationViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          WallPostModerationViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  WallPostModerationViewModelFamily._()
    : super(
        retry: null,
        name: r'wallPostModerationViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// An admin's delete action on one post. Family-keyed by `postId`,
  /// mirroring `MembershipDecisionViewModel.remove()`'s shape.

  WallPostModerationViewModelProvider call(String postId) =>
      WallPostModerationViewModelProvider._(argument: postId, from: this);

  @override
  String toString() => r'wallPostModerationViewModelProvider';
}

/// An admin's delete action on one post. Family-keyed by `postId`,
/// mirroring `MembershipDecisionViewModel.remove()`'s shape.

abstract class _$WallPostModerationViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get postId => _$args;

  AsyncValue<void> build(String postId);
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
