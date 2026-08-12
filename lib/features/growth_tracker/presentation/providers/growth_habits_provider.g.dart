// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'growth_habits_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(growthHabits)
final growthHabitsProvider = GrowthHabitsProvider._();

final class GrowthHabitsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GrowthHabit>>,
          List<GrowthHabit>,
          FutureOr<List<GrowthHabit>>
        >
    with
        $FutureModifier<List<GrowthHabit>>,
        $FutureProvider<List<GrowthHabit>> {
  GrowthHabitsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'growthHabitsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$growthHabitsHash();

  @$internal
  @override
  $FutureProviderElement<List<GrowthHabit>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GrowthHabit>> create(Ref ref) {
    return growthHabits(ref);
  }
}

String _$growthHabitsHash() => r'aa32b7d64c2ba292d6ede175c8c2c9d33620db0c';
