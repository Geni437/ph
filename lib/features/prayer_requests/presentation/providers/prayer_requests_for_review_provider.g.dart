// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_requests_for_review_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Leader-only-or-admin in practice — RLS returns rows only for a
/// ministry the caller actually leads, plus every row for an admin; a
/// plain member gets an empty list back, not an error.

@ProviderFor(prayerRequestsForReview)
final prayerRequestsForReviewProvider = PrayerRequestsForReviewProvider._();

/// Leader-only-or-admin in practice — RLS returns rows only for a
/// ministry the caller actually leads, plus every row for an admin; a
/// plain member gets an empty list back, not an error.

final class PrayerRequestsForReviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdminPrayerRequest>>,
          List<AdminPrayerRequest>,
          FutureOr<List<AdminPrayerRequest>>
        >
    with
        $FutureModifier<List<AdminPrayerRequest>>,
        $FutureProvider<List<AdminPrayerRequest>> {
  /// Leader-only-or-admin in practice — RLS returns rows only for a
  /// ministry the caller actually leads, plus every row for an admin; a
  /// plain member gets an empty list back, not an error.
  PrayerRequestsForReviewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prayerRequestsForReviewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prayerRequestsForReviewHash();

  @$internal
  @override
  $FutureProviderElement<List<AdminPrayerRequest>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AdminPrayerRequest>> create(Ref ref) {
    return prayerRequestsForReview(ref);
  }
}

String _$prayerRequestsForReviewHash() =>
    r'bb60a2046a2c4e313865d76bfd355ee18570165e';
