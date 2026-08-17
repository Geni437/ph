import '../../../../core/error/result.dart';

/// One repository, parameterized by table name at every call site,
/// backing every table in `adminCatalogTables` — Supabase's `.from()`
/// already accepts a runtime string, so this needs no per-table
/// subclassing. Rows are `Map<String, dynamic>` rather than a Freezed
/// entity — a deliberate departure from this codebase's usual
/// "always Freezed entities" convention, since the whole point here is
/// genericity across tables with genuinely different column sets.
abstract class AdminCatalogRepository {
  Future<Result<List<Map<String, dynamic>>>> getRows({
    required String table,
    required String orderColumn,
  });

  Future<Result<void>> createRow({
    required String table,
    required Map<String, dynamic> data,
  });

  Future<Result<void>> updateRow({
    required String table,
    required String id,
    required Map<String, dynamic> data,
  });

  Future<Result<void>> deleteRow({required String table, required String id});
}
