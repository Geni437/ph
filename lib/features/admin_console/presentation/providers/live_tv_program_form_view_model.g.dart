// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_tv_program_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LiveTvProgramFormViewModel)
final liveTvProgramFormViewModelProvider =
    LiveTvProgramFormViewModelProvider._();

final class LiveTvProgramFormViewModelProvider
    extends $NotifierProvider<LiveTvProgramFormViewModel, AsyncValue<void>> {
  LiveTvProgramFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveTvProgramFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveTvProgramFormViewModelHash();

  @$internal
  @override
  LiveTvProgramFormViewModel create() => LiveTvProgramFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$liveTvProgramFormViewModelHash() =>
    r'a43d5686ff677d40e80d3eade6786f5238f7b183';

abstract class _$LiveTvProgramFormViewModel
    extends $Notifier<AsyncValue<void>> {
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
