// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_tv_programs_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(liveTvPrograms)
final liveTvProgramsProvider = LiveTvProgramsProvider._();

final class LiveTvProgramsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LiveTvProgram>>,
          List<LiveTvProgram>,
          FutureOr<List<LiveTvProgram>>
        >
    with
        $FutureModifier<List<LiveTvProgram>>,
        $FutureProvider<List<LiveTvProgram>> {
  LiveTvProgramsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveTvProgramsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveTvProgramsHash();

  @$internal
  @override
  $FutureProviderElement<List<LiveTvProgram>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LiveTvProgram>> create(Ref ref) {
    return liveTvPrograms(ref);
  }
}

String _$liveTvProgramsHash() => r'5d277e044e720b85b2e06baa8febe4e183d4d880';
