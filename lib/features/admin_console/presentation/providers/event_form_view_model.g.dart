// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Backs both creating a new event and editing an existing one. Only
/// whether an id is passed to `save` decides which repository method
/// runs — the same shape `SermonFormViewModel` established.

@ProviderFor(EventFormViewModel)
final eventFormViewModelProvider = EventFormViewModelProvider._();

/// Backs both creating a new event and editing an existing one. Only
/// whether an id is passed to `save` decides which repository method
/// runs — the same shape `SermonFormViewModel` established.
final class EventFormViewModelProvider
    extends $NotifierProvider<EventFormViewModel, AsyncValue<void>> {
  /// Backs both creating a new event and editing an existing one. Only
  /// whether an id is passed to `save` decides which repository method
  /// runs — the same shape `SermonFormViewModel` established.
  EventFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eventFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eventFormViewModelHash();

  @$internal
  @override
  EventFormViewModel create() => EventFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$eventFormViewModelHash() =>
    r'4705a98d2099f7b7ec406e1bb22a19834f2f26af';

/// Backs both creating a new event and editing an existing one. Only
/// whether an id is passed to `save` decides which repository method
/// runs — the same shape `SermonFormViewModel` established.

abstract class _$EventFormViewModel extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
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
    element.handleCreate(ref, build);
  }
}
