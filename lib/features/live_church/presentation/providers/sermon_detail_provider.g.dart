// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sermon_detail_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sermonDetail)
final sermonDetailProvider = SermonDetailFamily._();

final class SermonDetailProvider
    extends $FunctionalProvider<AsyncValue<Sermon>, Sermon, FutureOr<Sermon>>
    with $FutureModifier<Sermon>, $FutureProvider<Sermon> {
  SermonDetailProvider._({
    required SermonDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'sermonDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sermonDetailHash();

  @override
  String toString() {
    return r'sermonDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Sermon> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Sermon> create(Ref ref) {
    final argument = this.argument as String;
    return sermonDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SermonDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sermonDetailHash() => r'a7e97146c23321dcadd36bf3d14d23699df62ead';

final class SermonDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Sermon>, String> {
  SermonDetailFamily._()
    : super(
        retry: null,
        name: r'sermonDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SermonDetailProvider call(String sermonId) =>
      SermonDetailProvider._(argument: sermonId, from: this);

  @override
  String toString() => r'sermonDetailProvider';
}
