// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_call_participation_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in member's own join/leave action for one session.
/// Family-keyed by `groupCallId` — a browse list must let one card's
/// action show a loading state without freezing every other card's.

@ProviderFor(GroupCallParticipationViewModel)
final groupCallParticipationViewModelProvider =
    GroupCallParticipationViewModelFamily._();

/// The signed-in member's own join/leave action for one session.
/// Family-keyed by `groupCallId` — a browse list must let one card's
/// action show a loading state without freezing every other card's.
final class GroupCallParticipationViewModelProvider
    extends
        $NotifierProvider<GroupCallParticipationViewModel, AsyncValue<void>> {
  /// The signed-in member's own join/leave action for one session.
  /// Family-keyed by `groupCallId` — a browse list must let one card's
  /// action show a loading state without freezing every other card's.
  GroupCallParticipationViewModelProvider._({
    required GroupCallParticipationViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'groupCallParticipationViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupCallParticipationViewModelHash();

  @override
  String toString() {
    return r'groupCallParticipationViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  GroupCallParticipationViewModel create() => GroupCallParticipationViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GroupCallParticipationViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupCallParticipationViewModelHash() =>
    r'dd80bffb6905dac90f29fa3926afc3e6bae48c10';

/// The signed-in member's own join/leave action for one session.
/// Family-keyed by `groupCallId` — a browse list must let one card's
/// action show a loading state without freezing every other card's.

final class GroupCallParticipationViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          GroupCallParticipationViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  GroupCallParticipationViewModelFamily._()
    : super(
        retry: null,
        name: r'groupCallParticipationViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The signed-in member's own join/leave action for one session.
  /// Family-keyed by `groupCallId` — a browse list must let one card's
  /// action show a loading state without freezing every other card's.

  GroupCallParticipationViewModelProvider call(String groupCallId) =>
      GroupCallParticipationViewModelProvider._(
        argument: groupCallId,
        from: this,
      );

  @override
  String toString() => r'groupCallParticipationViewModelProvider';
}

/// The signed-in member's own join/leave action for one session.
/// Family-keyed by `groupCallId` — a browse list must let one card's
/// action show a loading state without freezing every other card's.

abstract class _$GroupCallParticipationViewModel
    extends $Notifier<AsyncValue<void>> {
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
