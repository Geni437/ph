import 'package:supabase_flutter/supabase_flutter.dart';

/// `log_date` is a bare `date` column — PostgREST expects `YYYY-MM-DD`,
/// not a full ISO-8601 timestamp. Hand-rolled, same "no intl" convention
/// `formatShortDate` established.
String _formatDate(DateTime date) {
  final String year = date.year.toString().padLeft(4, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Thin wrapper over the `growth_habits`/`growth_habit_logs` tables.
/// Throws raw exceptions — never catches; the repository is
/// responsible for converting them to a `Failure`.
class GrowthTrackerRemoteDataSource {
  GrowthTrackerRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getHabitRows() async {
    final rows = await _client
        .from('growth_habits')
        .select()
        .order('sort_order');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getMyLogRows(String userId) async {
    final rows = await _client
        .from('growth_habit_logs')
        .select('habit_id, log_date')
        .eq('user_id', userId);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertCheckIn({
    required String userId,
    required String habitId,
    required DateTime date,
  }) {
    return _client.from('growth_habit_logs').insert({
      'user_id': userId,
      'habit_id': habitId,
      'log_date': _formatDate(date),
    });
  }

  Future<void> deleteCheckIn({
    required String userId,
    required String habitId,
    required DateTime date,
  }) {
    return _client
        .from('growth_habit_logs')
        .delete()
        .eq('user_id', userId)
        .eq('habit_id', habitId)
        .eq('log_date', _formatDate(date));
  }
}
