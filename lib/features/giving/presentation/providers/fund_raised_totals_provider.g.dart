// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fund_raised_totals_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Fund id -> total succeeded-gift cents, for the campaign progress
/// bars on the causes list and fund detail screens.

@ProviderFor(fundRaisedTotals)
final fundRaisedTotalsProvider = FundRaisedTotalsProvider._();

/// Fund id -> total succeeded-gift cents, for the campaign progress
/// bars on the causes list and fund detail screens.

final class FundRaisedTotalsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, int>>,
          Map<String, int>,
          FutureOr<Map<String, int>>
        >
    with $FutureModifier<Map<String, int>>, $FutureProvider<Map<String, int>> {
  /// Fund id -> total succeeded-gift cents, for the campaign progress
  /// bars on the causes list and fund detail screens.
  FundRaisedTotalsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fundRaisedTotalsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fundRaisedTotalsHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, int>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, int>> create(Ref ref) {
    return fundRaisedTotals(ref);
  }
}

String _$fundRaisedTotalsHash() => r'e308bd976f7efceac909ca9dd57250d6c7be48b5';
