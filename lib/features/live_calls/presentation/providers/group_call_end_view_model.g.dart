// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_call_end_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Host-only in intent (enforced by RLS, not a client-side check) — ends
/// a session for every participant. Reachable from both the in-call
/// screen's host controls and the admin session-management screen.
/// Family-keyed by `groupCallId`.

@ProviderFor(GroupCallEndViewModel)
final groupCallEndViewModelProvider = GroupCallEndViewModelFamily._();

/// Host-only in intent (enforced by RLS, not a client-side check) — ends
/// a session for every participant. Reachable from both the in-call
/// screen's host controls and the admin session-management screen.
/// Family-keyed by `groupCallId`.
final class GroupCallEndViewModelProvider
    extends $NotifierProvider<GroupCallEndViewModel, AsyncValue<void>> {
  /// Host-only in intent (enforced by RLS, not a client-side check) — ends
  /// a session for every participant. Reachable from both the in-call
  /// screen's host controls and the admin session-management screen.
  /// Family-keyed by `groupCallId`.
  GroupCallEndViewModelProvider._({
    required GroupCallEndViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'groupCallEndViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupCallEndViewModelHash();

  @override
  String toString() {
    return r'groupCallEndViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  GroupCallEndViewModel create() => GroupCallEndViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GroupCallEndViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupCallEndViewModelHash() =>
    r'48adbd39460c8b874c5b4221c989dc69a1741492';

/// Host-only in intent (enforced by RLS, not a client-side check) — ends
/// a session for every participant. Reachable from both the in-call
/// screen's host controls and the admin session-management screen.
/// Family-keyed by `groupCallId`.

final class GroupCallEndViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          GroupCallEndViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  GroupCallEndViewModelFamily._()
    : super(
        retry: null,
        name: r'groupCallEndViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Host-only in intent (enforced by RLS, not a client-side check) — ends
  /// a session for every participant. Reachable from both the in-call
  /// screen's host controls and the admin session-management screen.
  /// Family-keyed by `groupCallId`.

  GroupCallEndViewModelProvider call(String groupCallId) =>
      GroupCallEndViewModelProvider._(argument: groupCallId, from: this);

  @override
  String toString() => r'groupCallEndViewModelProvider';
}

/// Host-only in intent (enforced by RLS, not a client-side check) — ends
/// a session for every participant. Reachable from both the in-call
/// screen's host controls and the admin session-management screen.
/// Family-keyed by `groupCallId`.

abstract class _$GroupCallEndViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get groupCallId => _$args;

  AsyncValue<void> build(String groupCallId);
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
