// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_habit_log_dates_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myHabitLogDates)
final myHabitLogDatesProvider = MyHabitLogDatesProvider._();

final class MyHabitLogDatesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<HabitLogDate>>,
          List<HabitLogDate>,
          FutureOr<List<HabitLogDate>>
        >
    with
        $FutureModifier<List<HabitLogDate>>,
        $FutureProvider<List<HabitLogDate>> {
  MyHabitLogDatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myHabitLogDatesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myHabitLogDatesHash();

  @$internal
  @override
  $FutureProviderElement<List<HabitLogDate>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<HabitLogDate>> create(Ref ref) {
    return myHabitLogDates(ref);
  }
}

String _$myHabitLogDatesHash() => r'98eaf97b8f2e7179a361728c50b86589f1fd0ebb';
