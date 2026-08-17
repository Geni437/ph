import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/admin_catalog_repository_impl.dart';
import '../../domain/catalog_table_spec.dart';
import 'catalog_rows_provider.dart';

part 'catalog_form_view_model.g.dart';

/// Backs both creating a new row and editing an existing one for
/// whichever table [spec] identifies — one view model instance per
/// table (family-keyed by [spec]), branching create-vs-update on
/// whether an id was passed to `save`, the same shape
/// `TestimonyFormViewModel`/`DreamEntryFormViewModel` established.
@riverpod
class CatalogFormViewModel extends _$CatalogFormViewModel {
  @override
  AsyncValue<void> build(CatalogTableSpec spec) => const AsyncData(null);

  /// Only whether [id] is passed decides which repository method runs.
  Future<void> save({required Map<String, dynamic> data, String? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(adminCatalogRepositoryProvider);
    final result = id == null
        ? await repository.createRow(table: spec.table, data: data)
        : await repository.updateRow(table: spec.table, id: id, data: data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(catalogRowsProvider(spec));
  }
}
