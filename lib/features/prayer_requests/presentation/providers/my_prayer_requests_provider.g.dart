// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_prayer_requests_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myPrayerRequests)
final myPrayerRequestsProvider = MyPrayerRequestsProvider._();

final class MyPrayerRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PrayerRequest>>,
          List<PrayerRequest>,
          FutureOr<List<PrayerRequest>>
        >
    with
        $FutureModifier<List<PrayerRequest>>,
        $FutureProvider<List<PrayerRequest>> {
  MyPrayerRequestsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myPrayerRequestsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myPrayerRequestsHash();

  @$internal
  @override
  $FutureProviderElement<List<PrayerRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PrayerRequest>> create(Ref ref) {
    return myPrayerRequests(ref);
  }
}

String _$myPrayerRequestsHash() => r'039b2234eccee4c06ce9832eeef24683c90d58c1';
