// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reaction_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A member's one-directional "praying" tap on one post. Family-keyed
/// by `postId` — a feed of posts must let one post's reaction button
/// show a loading state without freezing every other post's button
/// too, the same reasoning `RsvpViewModel`/`MembershipViewModel` used.

@ProviderFor(ReactionViewModel)
final reactionViewModelProvider = ReactionViewModelFamily._();

/// A member's one-directional "praying" tap on one post. Family-keyed
/// by `postId` — a feed of posts must let one post's reaction button
/// show a loading state without freezing every other post's button
/// too, the same reasoning `RsvpViewModel`/`MembershipViewModel` used.
final class ReactionViewModelProvider
    extends $NotifierProvider<ReactionViewModel, AsyncValue<void>> {
  /// A member's one-directional "praying" tap on one post. Family-keyed
  /// by `postId` — a feed of posts must let one post's reaction button
  /// show a loading state without freezing every other post's button
  /// too, the same reasoning `RsvpViewModel`/`MembershipViewModel` used.
  ReactionViewModelProvider._({
    required ReactionViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'reactionViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reactionViewModelHash();

  @override
  String toString() {
    return r'reactionViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ReactionViewModel create() => ReactionViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReactionViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reactionViewModelHash() => r'8ce4a677ef482eaeceeebfea1da2833a62d5e120';

/// A member's one-directional "praying" tap on one post. Family-keyed
/// by `postId` — a feed of posts must let one post's reaction button
/// show a loading state without freezing every other post's button
/// too, the same reasoning `RsvpViewModel`/`MembershipViewModel` used.

final class ReactionViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          ReactionViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  ReactionViewModelFamily._()
    : super(
        retry: null,
        name: r'reactionViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A member's one-directional "praying" tap on one post. Family-keyed
  /// by `postId` — a feed of posts must let one post's reaction button
  /// show a loading state without freezing every other post's button
  /// too, the same reasoning `RsvpViewModel`/`MembershipViewModel` used.

  ReactionViewModelProvider call(String postId) =>
      ReactionViewModelProvider._(argument: postId, from: this);

  @override
  String toString() => r'reactionViewModelProvider';
}

/// A member's one-directional "praying" tap on one post. Family-keyed
/// by `postId` — a feed of posts must let one post's reaction button
/// show a loading state without freezing every other post's button
/// too, the same reasoning `RsvpViewModel`/`MembershipViewModel` used.

abstract class _$ReactionViewModel extends $Notifier<AsyncValue<void>> {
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
