// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rsvp_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Family-keyed by `eventId` — a list of event cards must let one card's
/// RSVP button show a loading state without freezing every other card's
/// button too, the same reasoning `RecurringGiftCancelViewModel` used in
/// Phase 4.

@ProviderFor(RsvpViewModel)
final rsvpViewModelProvider = RsvpViewModelFamily._();

/// Family-keyed by `eventId` — a list of event cards must let one card's
/// RSVP button show a loading state without freezing every other card's
/// button too, the same reasoning `RecurringGiftCancelViewModel` used in
/// Phase 4.
final class RsvpViewModelProvider
    extends $NotifierProvider<RsvpViewModel, AsyncValue<void>> {
  /// Family-keyed by `eventId` — a list of event cards must let one card's
  /// RSVP button show a loading state without freezing every other card's
  /// button too, the same reasoning `RecurringGiftCancelViewModel` used in
  /// Phase 4.
  RsvpViewModelProvider._({
    required RsvpViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'rsvpViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$rsvpViewModelHash();

  @override
  String toString() {
    return r'rsvpViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RsvpViewModel create() => RsvpViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RsvpViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$rsvpViewModelHash() => r'9759bf16fbb47c4355b2b70eadb8f45dcc21d5bc';

/// Family-keyed by `eventId` — a list of event cards must let one card's
/// RSVP button show a loading state without freezing every other card's
/// button too, the same reasoning `RecurringGiftCancelViewModel` used in
/// Phase 4.

final class RsvpViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          RsvpViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  RsvpViewModelFamily._()
    : super(
        retry: null,
        name: r'rsvpViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Family-keyed by `eventId` — a list of event cards must let one card's
  /// RSVP button show a loading state without freezing every other card's
  /// button too, the same reasoning `RecurringGiftCancelViewModel` used in
  /// Phase 4.

  RsvpViewModelProvider call(String eventId) =>
      RsvpViewModelProvider._(argument: eventId, from: this);

  @override
  String toString() => r'rsvpViewModelProvider';
}

/// Family-keyed by `eventId` — a list of event cards must let one card's
/// RSVP button show a loading state without freezing every other card's
/// button too, the same reasoning `RecurringGiftCancelViewModel` used in
/// Phase 4.

abstract class _$RsvpViewModel extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get eventId => _$args;

  AsyncValue<void> build(String eventId);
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
