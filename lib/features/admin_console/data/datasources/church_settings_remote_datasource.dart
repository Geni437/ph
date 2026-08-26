import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over the singleton `church_settings` row. Throws raw
/// exceptions — never catches; the repository is responsible for
/// converting them to a `Failure`.
class ChurchSettingsRemoteDataSource {
  ChurchSettingsRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>> getChurchSettingsRow() {
    return _client.from('church_settings').select().single();
  }

  /// supabase-dart's `.update()` throws a client-side "missing WHERE
  /// clause" error if no filter is chained at all — confirmed live via
  /// the identical bug on `updateLiveStreamStatusRow`, which this
  /// mirrors. `.not('id', 'is', null)` satisfies that check without
  /// changing which row is updated (there is exactly one, and its `id`
  /// is never null).
  Future<void> updateChurchSettingsRow(Map<String, dynamic> data) {
    return _client.from('church_settings').update(data).not('id', 'is', null);
  }
}
