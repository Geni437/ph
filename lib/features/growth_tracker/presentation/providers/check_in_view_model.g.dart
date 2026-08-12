// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_in_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A member's check-in toggle for one habit. Family-keyed by `habitId`
/// — a list of habits must let one tile's toggle show a loading state
/// without freezing every other tile's toggle too, the same reasoning
/// `RsvpViewModel`/`MembershipViewModel` used.

@ProviderFor(CheckInViewModel)
final checkInViewModelProvider = CheckInViewModelFamily._();

/// A member's check-in toggle for one habit. Family-keyed by `habitId`
/// — a list of habits must let one tile's toggle show a loading state
/// without freezing every other tile's toggle too, the same reasoning
/// `RsvpViewModel`/`MembershipViewModel` used.
final class CheckInViewModelProvider
    extends $NotifierProvider<CheckInViewModel, AsyncValue<void>> {
  /// A member's check-in toggle for one habit. Family-keyed by `habitId`
  /// — a list of habits must let one tile's toggle show a loading state
  /// without freezing every other tile's toggle too, the same reasoning
  /// `RsvpViewModel`/`MembershipViewModel` used.
  CheckInViewModelProvider._({
    required CheckInViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'checkInViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$checkInViewModelHash();

  @override
  String toString() {
    return r'checkInViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CheckInViewModel create() => CheckInViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CheckInViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$checkInViewModelHash() => r'55c1d546dae94913850a767b13f7b75745b7c77b';

/// A member's check-in toggle for one habit. Family-keyed by `habitId`
/// — a list of habits must let one tile's toggle show a loading state
/// without freezing every other tile's toggle too, the same reasoning
/// `RsvpViewModel`/`MembershipViewModel` used.

final class CheckInViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          CheckInViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  CheckInViewModelFamily._()
    : super(
        retry: null,
        name: r'checkInViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A member's check-in toggle for one habit. Family-keyed by `habitId`
  /// — a list of habits must let one tile's toggle show a loading state
  /// without freezing every other tile's toggle too, the same reasoning
  /// `RsvpViewModel`/`MembershipViewModel` used.

  CheckInViewModelProvider call(String habitId) =>
      CheckInViewModelProvider._(argument: habitId, from: this);

  @override
  String toString() => r'checkInViewModelProvider';
}

/// A member's check-in toggle for one habit. Family-keyed by `habitId`
/// — a list of habits must let one tile's toggle show a loading state
/// without freezing every other tile's toggle too, the same reasoning
/// `RsvpViewModel`/`MembershipViewModel` used.

abstract class _$CheckInViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get habitId => _$args;

  AsyncValue<void> build(String habitId);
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
