import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over the singleton `prophetic_seed_campaign` row and the
/// admin-only read of `prophetic_seed_prayers`. Throws raw exceptions —
/// never catches; the repository is responsible for converting them to
/// a `Failure`.
class PropheticSeedAdminRemoteDataSource {
  PropheticSeedAdminRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>> getCampaignRow() {
    return _client.from('prophetic_seed_campaign').select().single();
  }

  /// supabase-dart's `.update()` throws a client-side "missing WHERE
  /// clause" error with no filter at all — see
  /// `ChurchSettingsRemoteDataSource.updateChurchSettingsRow` for the
  /// same fix applied here.
  Future<void> updateCampaignRow(Map<String, dynamic> data) {
    return _client
        .from('prophetic_seed_campaign')
        .update(data)
        .not('id', 'is', null);
  }

  Future<List<Map<String, dynamic>>> getPrayerRows() {
    return _client
        .from('prophetic_seed_prayers')
        .select()
        .order('created_at', ascending: false);
  }
}
