// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_call_detail_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One session by id, family-keyed — the detail and in-call screens
/// re-fetch this to notice status changes (e.g. the host ending it).

@ProviderFor(groupCallDetail)
final groupCallDetailProvider = GroupCallDetailFamily._();

/// One session by id, family-keyed — the detail and in-call screens
/// re-fetch this to notice status changes (e.g. the host ending it).

final class GroupCallDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<GroupCall>,
          GroupCall,
          FutureOr<GroupCall>
        >
    with $FutureModifier<GroupCall>, $FutureProvider<GroupCall> {
  /// One session by id, family-keyed — the detail and in-call screens
  /// re-fetch this to notice status changes (e.g. the host ending it).
  GroupCallDetailProvider._({
    required GroupCallDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'groupCallDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupCallDetailHash();

  @override
  String toString() {
    return r'groupCallDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GroupCall> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<GroupCall> create(Ref ref) {
    final argument = this.argument as String;
    return groupCallDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupCallDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupCallDetailHash() => r'eff0a92cf0b97f81b883a2e353e5f260e2951345';

/// One session by id, family-keyed — the detail and in-call screens
/// re-fetch this to notice status changes (e.g. the host ending it).

final class GroupCallDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<GroupCall>, String> {
  GroupCallDetailFamily._()
    : super(
        retry: null,
        name: r'groupCallDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One session by id, family-keyed — the detail and in-call screens
  /// re-fetch this to notice status changes (e.g. the host ending it).

  GroupCallDetailProvider call(String groupCallId) =>
      GroupCallDetailProvider._(argument: groupCallId, from: this);

  @override
  String toString() => r'groupCallDetailProvider';
}
