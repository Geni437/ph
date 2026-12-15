import 'package:supabase_flutter/supabase_flutter.dart';

typedef ReactionCount = ({int hearts, int thumbs, String? mine});

/// Raw Supabase access for testimonies. Throws; the repository maps errors
/// to failures.
class TestimoniesRemoteDataSource {
  TestimoniesRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> publishedRows({required int limit}) async {
    final rows = await _client
        .from('testimonies')
        .select()
        .eq('is_published', true)
        .order('created_at', ascending: false)
        .limit(limit);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>?> row(String id) =>
      _client.from('testimonies').select().eq('id', id).eq('is_published', true).maybeSingle();

  Future<Map<String, ReactionCount>> counts(List<String> ids) async {
    if (ids.isEmpty) return {};
    final rows = await _client.rpc<List<dynamic>>('testimony_reaction_counts', params: {'p_ids': ids});
    return {
      for (final r in List<Map<String, dynamic>>.from(rows))
        r['testimony_id'] as String: (
          hearts: (r['hearts'] as num).toInt(),
          thumbs: (r['thumbs'] as num).toInt(),
          mine: r['my_reaction'] as String?,
        ),
    };
  }

  Future<void> upsertReaction(Map<String, dynamic> row) =>
      _client.from('testimony_reactions').upsert(row, onConflict: 'testimony_id,user_id');

  Future<void> deleteReaction(String testimonyId, String userId) =>
      _client.from('testimony_reactions').delete().eq('testimony_id', testimonyId).eq('user_id', userId);

  // Staff
  Future<List<Map<String, dynamic>>> allRows() async {
    final rows = await _client
        .from('testimonies')
        .select('*, testimony_reactions(kind)')
        .order('created_at', ascending: false)
        .limit(500);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertTestimony(Map<String, dynamic> row) => _client.from('testimonies').insert(row);

  Future<void> updateTestimony(String id, Map<String, dynamic> row) =>
      _client.from('testimonies').update(row).eq('id', id);

  Future<void> deleteTestimony(String id) => _client.from('testimonies').delete().eq('id', id);
}
