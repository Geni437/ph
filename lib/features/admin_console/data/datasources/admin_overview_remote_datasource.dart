import 'package:supabase_flutter/supabase_flutter.dart';

/// Dashboard-only aggregate counts that don't belong to any single
/// feature's repository — every other count the Overview screen shows
/// (events, sermons, announcements, gifts, pending approvals) is read
/// straight off an existing feature's own repository/provider instead
/// of being duplicated here. Throws raw exceptions — never catches; the
/// repository is responsible for converting them to a `Failure`.
class AdminOverviewRemoteDataSource {
  AdminOverviewRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<int> getTotalUserCount() async {
    final response = await _client
        .from('profiles')
        .select()
        .count(
          CountOption.exact,
        );
    return response.count;
  }

  Future<int> getNewUserCount(DateTime since) async {
    final response = await _client
        .from('profiles')
        .select()
        .gte('created_at', since.toUtc().toIso8601String())
        .count(CountOption.exact);
    return response.count;
  }
}
