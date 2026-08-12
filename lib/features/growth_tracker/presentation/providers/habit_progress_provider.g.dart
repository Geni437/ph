// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_progress_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Pure derived provider — combines the two already-fetched lists into
/// one per-habit view, the same "derive from already-fetched lists"
/// shape `filteredMinistriesProvider` uses rather than a bespoke
/// joined query.

@ProviderFor(habitProgress)
final habitProgressProvider = HabitProgressProvider._();

/// Pure derived provider — combines the two already-fetched lists into
/// one per-habit view, the same "derive from already-fetched lists"
/// shape `filteredMinistriesProvider` uses rather than a bespoke
/// joined query.

final class HabitProgressProvider
    extends
        $FunctionalProvider<
          List<HabitProgress>,
          List<HabitProgress>,
          List<HabitProgress>
        >
    with $Provider<List<HabitProgress>> {
  /// Pure derived provider — combines the two already-fetched lists into
  /// one per-habit view, the same "derive from already-fetched lists"
  /// shape `filteredMinistriesProvider` uses rather than a bespoke
  /// joined query.
  HabitProgressProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'habitProgressProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$habitProgressHash();

  @$internal
  @override
  $ProviderElement<List<HabitProgress>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<HabitProgress> create(Ref ref) {
    return habitProgress(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<HabitProgress> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<HabitProgress>>(value),
    );
  }
}

String _$habitProgressHash() => r'2065501832d428a551b8bc5c4741ef641b79f68d';
