// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_call_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Backs both creating a new session and editing an existing one — same
/// "id present -> update, else -> create" convention as
/// `MinistryFormViewModel`/`SermonFormViewModel`.

@ProviderFor(GroupCallFormViewModel)
final groupCallFormViewModelProvider = GroupCallFormViewModelProvider._();

/// Backs both creating a new session and editing an existing one — same
/// "id present -> update, else -> create" convention as
/// `MinistryFormViewModel`/`SermonFormViewModel`.
final class GroupCallFormViewModelProvider
    extends $NotifierProvider<GroupCallFormViewModel, AsyncValue<void>> {
  /// Backs both creating a new session and editing an existing one — same
  /// "id present -> update, else -> create" convention as
  /// `MinistryFormViewModel`/`SermonFormViewModel`.
  GroupCallFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'groupCallFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$groupCallFormViewModelHash();

  @$internal
  @override
  GroupCallFormViewModel create() => GroupCallFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$groupCallFormViewModelHash() =>
    r'2d5dcfcfb59df893e5d5bd8c9ea33fa7edc1f6b9';

/// Backs both creating a new session and editing an existing one — same
/// "id present -> update, else -> create" convention as
/// `MinistryFormViewModel`/`SermonFormViewModel`.

abstract class _$GroupCallFormViewModel extends $Notifier<AsyncValue<void>> {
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
