import 'package:supabase_flutter/supabase_flutter.dart';

const String _withFundName = '*, funds(name)';

// Only `gifts`/`recurring_gifts` have two joinable relationships that
// could ever be ambiguous — `fund_id`/`user_id`, both single FKs to a
// different table (`funds`/`profiles`), so no `!column` disambiguation
// is needed here the way `dream_entries`'/`prayer_requests`' two FKs to
// the *same* table (`profiles`) required.
const String _withFundAndMemberName = '*, funds(name), profiles(display_name)';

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

  /// Every member's gifts — RLS (`gifts_admin_select`) is the only
  /// enforcement; a non-admin caller gets an empty list back, not an
  /// error, the same "no client-side role check" reasoning every prior
  /// phase's own review-queue fetch used.
  Future<List<Map<String, dynamic>>> getAllGiftRows() async {
    final rows = await _client
        .from('gifts')
        .select(_withFundAndMemberName)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getAllRecurringGiftRows() async {
    final rows = await _client
        .from('recurring_gifts')
        .select(_withFundAndMemberName)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Every fund regardless of active state — unlike [getFundRows], which
  /// only returns active ones for the member giving screen.
  Future<List<Map<String, dynamic>>> getAllFundRows() async {
    final rows = await _client.from('funds').select().order('sort_order');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertFund(Map<String, dynamic> data) {
    return _client.from('funds').insert(data);
  }

  Future<void> updateFundRow(String fundId, Map<String, dynamic> data) {
    return _client.from('funds').update(data).eq('id', fundId);
  }

  Future<void> deleteFundRow(String fundId) {
    return _client.from('funds').delete().eq('id', fundId);
  }

  Future<List<Map<String, dynamic>>> getFundRaisedTotalsRows() async {
    final rows = await _client.rpc<List<dynamic>>('get_fund_raised_totals');
    return List<Map<String, dynamic>>.from(rows);
  }
}
