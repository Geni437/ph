// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_call_cancel_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// An admin cancelling a not-yet-started session. Family-keyed by
/// `groupCallId` — a list must let one card's cancel action show a
/// loading state without freezing every other card's.

@ProviderFor(GroupCallCancelViewModel)
final groupCallCancelViewModelProvider = GroupCallCancelViewModelFamily._();

/// An admin cancelling a not-yet-started session. Family-keyed by
/// `groupCallId` — a list must let one card's cancel action show a
/// loading state without freezing every other card's.
final class GroupCallCancelViewModelProvider
    extends $NotifierProvider<GroupCallCancelViewModel, AsyncValue<void>> {
  /// An admin cancelling a not-yet-started session. Family-keyed by
  /// `groupCallId` — a list must let one card's cancel action show a
  /// loading state without freezing every other card's.
  GroupCallCancelViewModelProvider._({
    required GroupCallCancelViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'groupCallCancelViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$groupCallCancelViewModelHash();

  @override
  String toString() {
    return r'groupCallCancelViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  GroupCallCancelViewModel create() => GroupCallCancelViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GroupCallCancelViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$groupCallCancelViewModelHash() =>
    r'61cc34f1cf3022507fb0f69eefe215d6bb929f79';

/// An admin cancelling a not-yet-started session. Family-keyed by
/// `groupCallId` — a list must let one card's cancel action show a
/// loading state without freezing every other card's.

final class GroupCallCancelViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          GroupCallCancelViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  GroupCallCancelViewModelFamily._()
    : super(
        retry: null,
        name: r'groupCallCancelViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// An admin cancelling a not-yet-started session. Family-keyed by
  /// `groupCallId` — a list must let one card's cancel action show a
  /// loading state without freezing every other card's.

  GroupCallCancelViewModelProvider call(String groupCallId) =>
      GroupCallCancelViewModelProvider._(argument: groupCallId, from: this);

  @override
  String toString() => r'groupCallCancelViewModelProvider';
}

/// An admin cancelling a not-yet-started session. Family-keyed by
/// `groupCallId` — a list must let one card's cancel action show a
/// loading state without freezing every other card's.

abstract class _$GroupCallCancelViewModel extends $Notifier<AsyncValue<void>> {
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
