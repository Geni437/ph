// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ministry_members_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Leader-only in practice — RLS returns rows only when the caller
/// actually leads this ministry (or is an admin); a non-leader gets an
/// empty list back, not an error. Family-keyed by `ministryId`.

@ProviderFor(ministryMembers)
final ministryMembersProvider = MinistryMembersFamily._();

/// Leader-only in practice — RLS returns rows only when the caller
/// actually leads this ministry (or is an admin); a non-leader gets an
/// empty list back, not an error. Family-keyed by `ministryId`.

final class MinistryMembersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MinistryMember>>,
          List<MinistryMember>,
          FutureOr<List<MinistryMember>>
        >
    with
        $FutureModifier<List<MinistryMember>>,
        $FutureProvider<List<MinistryMember>> {
  /// Leader-only in practice — RLS returns rows only when the caller
  /// actually leads this ministry (or is an admin); a non-leader gets an
  /// empty list back, not an error. Family-keyed by `ministryId`.
  MinistryMembersProvider._({
    required MinistryMembersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'ministryMembersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$ministryMembersHash();

  @override
  String toString() {
    return r'ministryMembersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<MinistryMember>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MinistryMember>> create(Ref ref) {
    final argument = this.argument as String;
    return ministryMembers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MinistryMembersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ministryMembersHash() => r'1d60b77522c0ceb06ce34e1ec46b1c1ef5794be1';

/// Leader-only in practice — RLS returns rows only when the caller
/// actually leads this ministry (or is an admin); a non-leader gets an
/// empty list back, not an error. Family-keyed by `ministryId`.

final class MinistryMembersFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<MinistryMember>>, String> {
  MinistryMembersFamily._()
    : super(
        retry: null,
        name: r'ministryMembersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Leader-only in practice — RLS returns rows only when the caller
  /// actually leads this ministry (or is an admin); a non-leader gets an
  /// empty list back, not an error. Family-keyed by `ministryId`.

  MinistryMembersProvider call(String ministryId) =>
      MinistryMembersProvider._(argument: ministryId, from: this);

  @override
  String toString() => r'ministryMembersProvider';
}
