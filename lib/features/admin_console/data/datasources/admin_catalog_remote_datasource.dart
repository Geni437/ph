import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin, runtime-table-name-parameterized wrapper — every catalog table
/// this backs uses the exact same select/insert/update/delete shape, so
/// one datasource covers all of them instead of eight near-identical
/// ones. Throws raw exceptions — never catches; the repository is
/// responsible for converting them to a `Failure`.
class AdminCatalogRemoteDataSource {
  AdminCatalogRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getRows({
    required String table,
    required String orderColumn,
  }) async {
    final rows = await _client.from(table).select().order(orderColumn);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertRow({
    required String table,
    required Map<String, dynamic> data,
  }) {
    return _client.from(table).insert(data);
  }

  Future<void> updateRow({
    required String table,
    required String id,
    required Map<String, dynamic> data,
  }) {
    return _client.from(table).update(data).eq('id', id);
  }

  Future<void> deleteRow({required String table, required String id}) {
    return _client.from(table).delete().eq('id', id);
  }
}
