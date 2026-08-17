// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Backs both composing a new notification and editing an existing
/// (not-yet-due) one. Only whether an id is passed to `save` decides
/// which repository method runs — the same shape `SermonFormViewModel`
/// established.

@ProviderFor(NotificationFormViewModel)
final notificationFormViewModelProvider = NotificationFormViewModelProvider._();

/// Backs both composing a new notification and editing an existing
/// (not-yet-due) one. Only whether an id is passed to `save` decides
/// which repository method runs — the same shape `SermonFormViewModel`
/// established.
final class NotificationFormViewModelProvider
    extends $NotifierProvider<NotificationFormViewModel, AsyncValue<void>> {
  /// Backs both composing a new notification and editing an existing
  /// (not-yet-due) one. Only whether an id is passed to `save` decides
  /// which repository method runs — the same shape `SermonFormViewModel`
  /// established.
  NotificationFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationFormViewModelHash();

  @$internal
  @override
  NotificationFormViewModel create() => NotificationFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$notificationFormViewModelHash() =>
    r'a06726cb00649d388efd261f32f0241ddab66d87';

/// Backs both composing a new notification and editing an existing
/// (not-yet-due) one. Only whether an id is passed to `save` decides
/// which repository method runs — the same shape `SermonFormViewModel`
/// established.

abstract class _$NotificationFormViewModel extends $Notifier<AsyncValue<void>> {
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
