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

  /// No `.eq()` filter — there is exactly one row, the same pattern
  /// `updateLiveStreamStatusRow` uses for `live_stream_status`.
  Future<void> updateChurchSettingsRow(Map<String, dynamic> data) {
    return _client.from('church_settings').update(data);
  }
}
