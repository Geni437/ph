// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_membership_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in user's own membership/request for one ministry — null
/// if they've never requested to join (or have since left/been removed).
/// Family-keyed by `ministryId` since a screen may show several
/// ministries' membership state independently.

@ProviderFor(myMembership)
final myMembershipProvider = MyMembershipFamily._();

/// The signed-in user's own membership/request for one ministry — null
/// if they've never requested to join (or have since left/been removed).
/// Family-keyed by `ministryId` since a screen may show several
/// ministries' membership state independently.

final class MyMembershipProvider
    extends
        $FunctionalProvider<
          AsyncValue<MinistryMembership?>,
          MinistryMembership?,
          FutureOr<MinistryMembership?>
        >
    with
        $FutureModifier<MinistryMembership?>,
        $FutureProvider<MinistryMembership?> {
  /// The signed-in user's own membership/request for one ministry — null
  /// if they've never requested to join (or have since left/been removed).
  /// Family-keyed by `ministryId` since a screen may show several
  /// ministries' membership state independently.
  MyMembershipProvider._({
    required MyMembershipFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myMembershipProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myMembershipHash();

  @override
  String toString() {
    return r'myMembershipProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<MinistryMembership?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MinistryMembership?> create(Ref ref) {
    final argument = this.argument as String;
    return myMembership(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MyMembershipProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myMembershipHash() => r'b7cf5cd89dde6b119be80b501d359e81d586834d';

/// The signed-in user's own membership/request for one ministry — null
/// if they've never requested to join (or have since left/been removed).
/// Family-keyed by `ministryId` since a screen may show several
/// ministries' membership state independently.

final class MyMembershipFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<MinistryMembership?>, String> {
  MyMembershipFamily._()
    : super(
        retry: null,
        name: r'myMembershipProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The signed-in user's own membership/request for one ministry — null
  /// if they've never requested to join (or have since left/been removed).
  /// Family-keyed by `ministryId` since a screen may show several
  /// ministries' membership state independently.

  MyMembershipProvider call(String ministryId) =>
      MyMembershipProvider._(argument: ministryId, from: this);

  @override
  String toString() => r'myMembershipProvider';
}
