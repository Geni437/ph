// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_tv_program_delete_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LiveTvProgramDeleteViewModel)
final liveTvProgramDeleteViewModelProvider =
    LiveTvProgramDeleteViewModelFamily._();

final class LiveTvProgramDeleteViewModelProvider
    extends $NotifierProvider<LiveTvProgramDeleteViewModel, AsyncValue<void>> {
  LiveTvProgramDeleteViewModelProvider._({
    required LiveTvProgramDeleteViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveTvProgramDeleteViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveTvProgramDeleteViewModelHash();

  @override
  String toString() {
    return r'liveTvProgramDeleteViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LiveTvProgramDeleteViewModel create() => LiveTvProgramDeleteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LiveTvProgramDeleteViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveTvProgramDeleteViewModelHash() =>
    r'035b40da2c8633e5770d1b450d1cc125d6861dd5';

final class LiveTvProgramDeleteViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          LiveTvProgramDeleteViewModel,
          AsyncValue<void>,
          AsyncValue<void>,
          AsyncValue<void>,
          String
        > {
  LiveTvProgramDeleteViewModelFamily._()
    : super(
        retry: null,
        name: r'liveTvProgramDeleteViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LiveTvProgramDeleteViewModelProvider call(String programId) =>
      LiveTvProgramDeleteViewModelProvider._(argument: programId, from: this);

  @override
  String toString() => r'liveTvProgramDeleteViewModelProvider';
}

abstract class _$LiveTvProgramDeleteViewModel
    extends $Notifier<AsyncValue<void>> {
  late final _$args = ref.$arg as String;
  String get programId => _$args;

  AsyncValue<void> build(String programId);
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
