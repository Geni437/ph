// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_rows_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Family-keyed by [spec] — every [CatalogTableSpec] in `adminCatalogTables`
/// is a top-level `const`, so passing the same instance from that list at
/// every call site gives Riverpod stable family-key identity for free, no
/// custom `==`/`hashCode` needed.

@ProviderFor(catalogRows)
final catalogRowsProvider = CatalogRowsFamily._();

/// Family-keyed by [spec] — every [CatalogTableSpec] in `adminCatalogTables`
/// is a top-level `const`, so passing the same instance from that list at
/// every call site gives Riverpod stable family-key identity for free, no
/// custom `==`/`hashCode` needed.

final class CatalogRowsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Map<String, dynamic>>>,
          List<Map<String, dynamic>>,
          FutureOr<List<Map<String, dynamic>>>
        >
    with
        $FutureModifier<List<Map<String, dynamic>>>,
        $FutureProvider<List<Map<String, dynamic>>> {
  /// Family-keyed by [spec] — every [CatalogTableSpec] in `adminCatalogTables`
  /// is a top-level `const`, so passing the same instance from that list at
  /// every call site gives Riverpod stable family-key identity for free, no
  /// custom `==`/`hashCode` needed.
  CatalogRowsProvider._({
    required CatalogRowsFamily super.from,
    required CatalogTableSpec super.argument,
  }) : super(
         retry: null,
         name: r'catalogRowsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$catalogRowsHash();

  @override
  String toString() {
    return r'catalogRowsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Map<String, dynamic>>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Map<String, dynamic>>> create(Ref ref) {
    final argument = this.argument as CatalogTableSpec;
    return catalogRows(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CatalogRowsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$catalogRowsHash() => r'73816191d21fde5f785a80c0feb63258ba225e42';

/// Family-keyed by [spec] — every [CatalogTableSpec] in `adminCatalogTables`
/// is a top-level `const`, so passing the same instance from that list at
/// every call site gives Riverpod stable family-key identity for free, no
/// custom `==`/`hashCode` needed.

final class CatalogRowsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<Map<String, dynamic>>>,
          CatalogTableSpec
        > {
  CatalogRowsFamily._()
    : super(
        retry: null,
        name: r'catalogRowsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Family-keyed by [spec] — every [CatalogTableSpec] in `adminCatalogTables`
  /// is a top-level `const`, so passing the same instance from that list at
  /// every call site gives Riverpod stable family-key identity for free, no
  /// custom `==`/`hashCode` needed.

  CatalogRowsProvider call(CatalogTableSpec spec) =>
      CatalogRowsProvider._(argument: spec, from: this);

  @override
  String toString() => r'catalogRowsProvider';
}
