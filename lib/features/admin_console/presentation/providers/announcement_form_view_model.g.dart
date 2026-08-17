// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcement_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Backs both creating a new announcement and editing an existing one.
/// Only whether an id is passed to `save` decides which repository
/// method runs — the same shape `SermonFormViewModel` established.

@ProviderFor(AnnouncementFormViewModel)
final announcementFormViewModelProvider = AnnouncementFormViewModelProvider._();

/// Backs both creating a new announcement and editing an existing one.
/// Only whether an id is passed to `save` decides which repository
/// method runs — the same shape `SermonFormViewModel` established.
final class AnnouncementFormViewModelProvider
    extends $NotifierProvider<AnnouncementFormViewModel, AsyncValue<void>> {
  /// Backs both creating a new announcement and editing an existing one.
  /// Only whether an id is passed to `save` decides which repository
  /// method runs — the same shape `SermonFormViewModel` established.
  AnnouncementFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'announcementFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$announcementFormViewModelHash();

  @$internal
  @override
  AnnouncementFormViewModel create() => AnnouncementFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$announcementFormViewModelHash() =>
    r'798e8ae9648ca92159d7b7d17186e0586c3b8809';

/// Backs both creating a new announcement and editing an existing one.
/// Only whether an id is passed to `save` decides which repository
/// method runs — the same shape `SermonFormViewModel` established.

abstract class _$AnnouncementFormViewModel extends $Notifier<AsyncValue<void>> {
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
