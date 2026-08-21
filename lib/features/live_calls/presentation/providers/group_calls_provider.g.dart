// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_calls_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every session, every status — browsable by any member (RLS grants
/// open select). Both the member browse screen and the admin dashboard's
/// Group tab partition by [GroupCallX.stage] client-side.

@ProviderFor(groupCalls)
final groupCallsProvider = GroupCallsProvider._();

/// Every session, every status — browsable by any member (RLS grants
/// open select). Both the member browse screen and the admin dashboard's
/// Group tab partition by [GroupCallX.stage] client-side.

final class GroupCallsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GroupCall>>,
          List<GroupCall>,
          FutureOr<List<GroupCall>>
        >
    with $FutureModifier<List<GroupCall>>, $FutureProvider<List<GroupCall>> {
  /// Every session, every status — browsable by any member (RLS grants
  /// open select). Both the member browse screen and the admin dashboard's
  /// Group tab partition by [GroupCallX.stage] client-side.
  GroupCallsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'groupCallsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$groupCallsHash();

  @$internal
  @override
  $FutureProviderElement<List<GroupCall>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GroupCall>> create(Ref ref) {
    return groupCalls(ref);
  }
}

String _$groupCallsHash() => r'6a2a5aaa5aa34c6ff913b74414fda89eea33de97';
