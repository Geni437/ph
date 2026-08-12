import 'package:supabase_flutter/supabase_flutter.dart';

const String _withFundName = '*, funds(name)';

/// Read-only — throws raw exceptions, never catches; the repository maps
/// them to a `Failure`. Every write to `gifts`/`recurring_gifts` happens
/// in a Supabase Edge Function, not here.
class GivingRemoteDataSource {
  GivingRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getFundRows() async {
    final rows = await _client
        .from('funds')
        .select()
        .eq('is_active', true)
        .order('sort_order');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getGiftHistoryRows(String userId) async {
    final rows = await _client
        .from('gifts')
        .select(_withFundName)
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getRecurringGiftRows(
    String userId,
  ) async {
    final rows = await _client
        .from('recurring_gifts')
        .select(_withFundName)
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }
}
