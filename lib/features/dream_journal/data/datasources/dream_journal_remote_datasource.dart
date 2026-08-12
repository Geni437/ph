import 'package:supabase_flutter/supabase_flutter.dart';

/// `dream_date` is a bare `date` column — PostgREST expects
/// `YYYY-MM-DD`, not a full ISO-8601 timestamp. Hand-rolled, same
/// "no intl" convention `formatShortDate`/Phase 9's `_formatDate`
/// established.
String _formatDate(DateTime date) {
  final String year = date.year.toString().padLeft(4, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

const String _mySelectWithTag = '*, dream_tags(name)';

// `dream_entries` has two FKs to `profiles` (`user_id`, `replied_by`),
// so the requester-profile embed must be disambiguated with `!user_id`
// — the same ambiguous-embed problem Phase 6 first hit with
// `ministry_members` and Phase 7 hit again with `prayer_requests`.
const String _reviewSelectWithJoins =
    '*, profiles!user_id(display_name), dream_tags(name)';

/// Thin wrapper over the `dream_entries`/`dream_tags` tables. Throws
/// raw exceptions — never catches; the repository is responsible for
/// converting them to a `Failure`. The review-side method has no
/// client-side "am I allowed to see this" check — RLS is the only
/// enforcement, by design.
class DreamJournalRemoteDataSource {
  DreamJournalRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getTagRows() async {
    final rows = await _client
        .from('dream_tags')
        .select()
        .order('sort_order');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getMyEntryRows(String userId) async {
    final rows = await _client
        .from('dream_entries')
        .select(_mySelectWithTag)
        .eq('user_id', userId)
        .order('dream_date', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertEntry({
    required String userId,
    required String description,
    required DateTime dreamDate,
    required bool isShared,
    String? title,
    String? mood,
    String? interpretationNotes,
    String? tagId,
  }) {
    return _client.from('dream_entries').insert({
      'user_id': userId,
      'title': title,
      'description': description,
      'dream_date': _formatDate(dreamDate),
      'mood': mood,
      'interpretation_notes': interpretationNotes,
      'tag_id': tagId,
      'is_shared': isShared,
    });
  }

  Future<void> updateEntryRow({
    required String id,
    required String description,
    required DateTime dreamDate,
    required bool isShared,
    String? title,
    String? mood,
    String? interpretationNotes,
    String? tagId,
  }) {
    return _client
        .from('dream_entries')
        .update({
          'title': title,
          'description': description,
          'dream_date': _formatDate(dreamDate),
          'mood': mood,
          'interpretation_notes': interpretationNotes,
          'tag_id': tagId,
          'is_shared': isShared,
        })
        .eq('id', id);
  }

  Future<void> deleteEntryRow(String id) {
    return _client.from('dream_entries').delete().eq('id', id);
  }

  Future<List<Map<String, dynamic>>> getSharedEntryRows() async {
    final rows = await _client
        .from('dream_entries')
        .select(_reviewSelectWithJoins)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> updateReply({
    required String id,
    required String reply,
    required String repliedBy,
  }) {
    return _client
        .from('dream_entries')
        .update({
          'interpretation_reply': reply,
          'replied_at': DateTime.now().toUtc().toIso8601String(),
          'replied_by': repliedBy,
        })
        .eq('id', id);
  }
}
