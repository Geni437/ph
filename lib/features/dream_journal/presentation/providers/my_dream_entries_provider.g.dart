// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_dream_entries_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myDreamEntries)
final myDreamEntriesProvider = MyDreamEntriesProvider._();

final class MyDreamEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DreamEntry>>,
          List<DreamEntry>,
          FutureOr<List<DreamEntry>>
        >
    with $FutureModifier<List<DreamEntry>>, $FutureProvider<List<DreamEntry>> {
  MyDreamEntriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myDreamEntriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myDreamEntriesHash();

  @$internal
  @override
  $FutureProviderElement<List<DreamEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DreamEntry>> create(Ref ref) {
    return myDreamEntries(ref);
  }
}

String _$myDreamEntriesHash() => r'c2a4335bf269c93e84f87519baa509dd7f60bf39';
