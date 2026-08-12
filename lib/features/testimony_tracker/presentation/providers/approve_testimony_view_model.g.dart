// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approve_testimony_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// An admin's approve action on one pending testimony. Family-keyed
/// by `testimonyId`, mirroring `PrayerRequestDecisionViewModel`'s
/// shape. Admin-only in practice, enforced by RLS.

@ProviderFor(ApproveTestimonyViewModel)
final approveTestimonyViewModelProvider = ApproveTestimonyViewModelFamily._();

/// An admin's approve action on one pending testimony. Family-keyed
/// by `testimonyId`, mirroring `PrayerRequestDecisionViewModel`'s
/// shape. Admin-only in practice, enforced by RLS.
final class ApproveTestimonyViewModelProvider
    extends $NotifierProvider<ApproveTestimonyViewModel, AsyncValue<void>> {
  /// An admin's approve action on one pending testimony. Family-keyed
  /// by `testimonyId`, mirroring `PrayerRequestDecisionViewModel`'s
  /// shape. Admin-only in practice, enforced by RLS.
  ApproveTestimonyViewModelProvider._({
    required ApproveTestimonyViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'approveTestimonyViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$approveTestimonyViewModelHash();

  @override
  String toString() {
    return r'approveTestimonyViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ApproveTestimonyViewModel create() => ApproveTestimonyViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ApproveTestimonyViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$approveTestimonyViewModelHash() =>
    r'aa209367e30fcceb8f2dfb47797b074eb6ed0ed5';

/// An admin's approve action on one pending testimony. Family-keyed
/// by `testimonyId`, mirroring `PrayerRequestDecisionViewModel`'s
/// shape. Admin-only in practice, enforced by RLS.

final class ApproveTestimonyViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          ApproveTestimonyViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  ApproveTestimonyViewModelFamily._()
    : super(
        retry: null,
        name: r'approveTestimonyViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// An admin's approve action on one pending testimony. Family-keyed
  /// by `testimonyId`, mirroring `PrayerRequestDecisionViewModel`'s
  /// shape. Admin-only in practice, enforced by RLS.

  ApproveTestimonyViewModelProvider call(String testimonyId) =>
      ApproveTestimonyViewModelProvider._(argument: testimonyId, from: this);

  @override
  String toString() => r'approveTestimonyViewModelProvider';
}

/// An admin's approve action on one pending testimony. Family-keyed
/// by `testimonyId`, mirroring `PrayerRequestDecisionViewModel`'s
/// shape. Admin-only in practice, enforced by RLS.

abstract class _$ApproveTestimonyViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get testimonyId => _$args;

  AsyncValue<void> build(String testimonyId);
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
