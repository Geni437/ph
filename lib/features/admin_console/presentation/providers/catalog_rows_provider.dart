import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/admin_catalog_repository_impl.dart';
import '../../domain/catalog_table_spec.dart';

part 'catalog_rows_provider.g.dart';

/// Family-keyed by [spec] — every [CatalogTableSpec] in `adminCatalogTables`
/// is a top-level `const`, so passing the same instance from that list at
/// every call site gives Riverpod stable family-key identity for free, no
/// custom `==`/`hashCode` needed.
@riverpod
Future<List<Map<String, dynamic>>> catalogRows(
  Ref ref,
  CatalogTableSpec spec,
) async {
  final repository = ref.watch(adminCatalogRepositoryProvider);
  final result = await repository.getRows(
    table: spec.table,
    orderColumn: spec.orderColumn,
  );
  return result.fold((failure) => throw failure, (data) => data);
}
