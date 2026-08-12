// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_reaction_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the signed-in user has already reacted to one post. Family-
/// keyed by `postId`, the same shape `myRsvpProvider`/`myMembershipProvider`
/// use.

@ProviderFor(myReaction)
final myReactionProvider = MyReactionFamily._();

/// Whether the signed-in user has already reacted to one post. Family-
/// keyed by `postId`, the same shape `myRsvpProvider`/`myMembershipProvider`
/// use.

final class MyReactionProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the signed-in user has already reacted to one post. Family-
  /// keyed by `postId`, the same shape `myRsvpProvider`/`myMembershipProvider`
  /// use.
  MyReactionProvider._({
    required MyReactionFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myReactionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myReactionHash();

  @override
  String toString() {
    return r'myReactionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    final argument = this.argument as String;
    return myReaction(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MyReactionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myReactionHash() => r'4783b306fd3ca6d7f32afce3dd70c0019011ee2e';

/// Whether the signed-in user has already reacted to one post. Family-
/// keyed by `postId`, the same shape `myRsvpProvider`/`myMembershipProvider`
/// use.

final class MyReactionFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<bool>, String> {
  MyReactionFamily._()
    : super(
        retry: null,
        name: r'myReactionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether the signed-in user has already reacted to one post. Family-
  /// keyed by `postId`, the same shape `myRsvpProvider`/`myMembershipProvider`
  /// use.

  MyReactionProvider call(String postId) =>
      MyReactionProvider._(argument: postId, from: this);

  @override
  String toString() => r'myReactionProvider';
}
