// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ministry_detail_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ministryDetail)
final ministryDetailProvider = MinistryDetailFamily._();

final class MinistryDetailProvider
    extends
        $FunctionalProvider<AsyncValue<Ministry>, Ministry, FutureOr<Ministry>>
    with $FutureModifier<Ministry>, $FutureProvider<Ministry> {
  MinistryDetailProvider._({
    required MinistryDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'ministryDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$ministryDetailHash();

  @override
  String toString() {
    return r'ministryDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Ministry> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Ministry> create(Ref ref) {
    final argument = this.argument as String;
    return ministryDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MinistryDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$ministryDetailHash() => r'519998426c7b76095f8cdf47b6b0ecd6fd027db8';

final class MinistryDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Ministry>, String> {
  MinistryDetailFamily._()
    : super(
        retry: null,
        name: r'ministryDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MinistryDetailProvider call(String ministryId) =>
      MinistryDetailProvider._(argument: ministryId, from: this);

  @override
  String toString() => r'ministryDetailProvider';
}
