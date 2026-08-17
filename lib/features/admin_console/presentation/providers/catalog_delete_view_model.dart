import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/admin_catalog_repository_impl.dart';
import '../../domain/catalog_table_spec.dart';
import 'catalog_rows_provider.dart';

part 'catalog_delete_view_model.g.dart';

/// An admin's delete action on one row of whichever table [spec]
/// identifies. Family-keyed by `(spec, id)` so one row's delete can
/// show a loading state without freezing every other row's delete
/// button too, the same reasoning `DeleteTestimonyViewModel` used.
@riverpod
class CatalogDeleteViewModel extends _$CatalogDeleteViewModel {
  @override
  AsyncValue<void> build(CatalogTableSpec spec, String id) =>
      const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(adminCatalogRepositoryProvider);
    final result = await repository.deleteRow(table: spec.table, id: id);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(catalogRowsProvider(spec));
  }
}
