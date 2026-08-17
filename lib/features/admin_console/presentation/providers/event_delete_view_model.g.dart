// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Family-keyed by event id, so one row's delete can show a loading state
/// without freezing every other row's delete button too.

@ProviderFor(EventDeleteViewModel)
final eventDeleteViewModelProvider = EventDeleteViewModelFamily._();

/// Family-keyed by event id, so one row's delete can show a loading state
/// without freezing every other row's delete button too.
final class EventDeleteViewModelProvider
    extends $NotifierProvider<EventDeleteViewModel, AsyncValue<void>> {
  /// Family-keyed by event id, so one row's delete can show a loading state
  /// without freezing every other row's delete button too.
  EventDeleteViewModelProvider._({
    required EventDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'eventDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$eventDeleteViewModelHash();

  @override
  String toString() {
    return r'eventDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  EventDeleteViewModel create() => EventDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is EventDeleteViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$eventDeleteViewModelHash() =>
    r'c1419acaf2c0bc5e9281ca5edf0b1dae0f22a6e0';

/// Family-keyed by event id, so one row's delete can show a loading state
/// without freezing every other row's delete button too.

final class EventDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          EventDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  EventDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'eventDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Family-keyed by event id, so one row's delete can show a loading state
  /// without freezing every other row's delete button too.

  EventDeleteViewModelProvider call(String eventId) =>
      EventDeleteViewModelProvider._(argument: eventId, from: this);

  @override
  String toString() => r'eventDeleteViewModelProvider';
}

/// Family-keyed by event id, so one row's delete can show a loading state
/// without freezing every other row's delete button too.

abstract class _$EventDeleteViewModel extends $Notifier<AsyncValue<void>> {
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
