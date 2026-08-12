// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interpretation_reply_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// An admin's reply action on one shared entry. Family-keyed by
/// `entryId`, mirroring `PrayerRequestDecisionViewModel`'s shape.

@ProviderFor(InterpretationReplyViewModel)
final interpretationReplyViewModelProvider =
    InterpretationReplyViewModelFamily._();

/// An admin's reply action on one shared entry. Family-keyed by
/// `entryId`, mirroring `PrayerRequestDecisionViewModel`'s shape.
final class InterpretationReplyViewModelProvider
    extends $NotifierProvider<InterpretationReplyViewModel, AsyncValue<void>> {
  /// An admin's reply action on one shared entry. Family-keyed by
  /// `entryId`, mirroring `PrayerRequestDecisionViewModel`'s shape.
  InterpretationReplyViewModelProvider._({
    required InterpretationReplyViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'interpretationReplyViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$interpretationReplyViewModelHash();

  @override
  String toString() {
    return r'interpretationReplyViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  InterpretationReplyViewModel create() => InterpretationReplyViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is InterpretationReplyViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$interpretationReplyViewModelHash() =>
    r'01a3514c7a94970f95c5243041834af8131dab10';

/// An admin's reply action on one shared entry. Family-keyed by
/// `entryId`, mirroring `PrayerRequestDecisionViewModel`'s shape.

final class InterpretationReplyViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          InterpretationReplyViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  InterpretationReplyViewModelFamily._()
    : super(
        retry: null,
        name: r'interpretationReplyViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// An admin's reply action on one shared entry. Family-keyed by
  /// `entryId`, mirroring `PrayerRequestDecisionViewModel`'s shape.

  InterpretationReplyViewModelProvider call(String entryId) =>
      InterpretationReplyViewModelProvider._(argument: entryId, from: this);

  @override
  String toString() => r'interpretationReplyViewModelProvider';
}

/// An admin's reply action on one shared entry. Family-keyed by
/// `entryId`, mirroring `PrayerRequestDecisionViewModel`'s shape.

abstract class _$InterpretationReplyViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get entryId => _$args;

  AsyncValue<void> build(String entryId);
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
