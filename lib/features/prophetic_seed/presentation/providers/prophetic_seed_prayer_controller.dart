import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/supabase_client_provider.dart';
import '../../../auth/domain/entities/auth_status.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';

enum PropheticSeedPrayerCategory { family, finances, health, career, salvation, other }

extension PropheticSeedPrayerCategoryX on PropheticSeedPrayerCategory {
  String get label => switch (this) {
    PropheticSeedPrayerCategory.family => 'Family',
    PropheticSeedPrayerCategory.finances => 'Finances',
    PropheticSeedPrayerCategory.health => 'Health',
    PropheticSeedPrayerCategory.career => 'Career',
    PropheticSeedPrayerCategory.salvation => 'Salvation',
    PropheticSeedPrayerCategory.other => 'Other',
  };

  String get _dbValue => name;
}

enum PropheticSeedPrayerStatus { idle, submitting, submitted, error }

class PropheticSeedPrayerState {
  const PropheticSeedPrayerState({
    this.status = PropheticSeedPrayerStatus.idle,
    this.errorMessage,
  });

  final PropheticSeedPrayerStatus status;
  final String? errorMessage;
}

/// Submits a prayer request to `prophetic_seed_prayers` — write-only from
/// this app; the ministry queries the table directly (see migration
/// 00067). No list/history UI for members, matching the one-off nature
/// of a yearly campaign ask.
class PropheticSeedPrayerController extends Notifier<PropheticSeedPrayerState> {
  @override
  PropheticSeedPrayerState build() => const PropheticSeedPrayerState();

  Future<bool> submit({
    required PropheticSeedPrayerCategory category,
    required String prayerText,
    required bool keepPrivate,
  }) async {
    final client = ref.read(supabaseClientProvider);
    final status = ref.read(authStateChangesProvider).value;
    final String? userId = switch (status) {
      AuthStatusAuthenticated(:final user) => user.id,
      _ => null,
    };
    if (client == null || userId == null) {
      state = const PropheticSeedPrayerState(
        status: PropheticSeedPrayerStatus.error,
        errorMessage: 'You need to be signed in to submit a prayer.',
      );
      return false;
    }

    state = const PropheticSeedPrayerState(status: PropheticSeedPrayerStatus.submitting);
    try {
      await client.from('prophetic_seed_prayers').insert({
        'user_id': userId,
        'category': category._dbValue,
        'prayer_text': prayerText.trim(),
        'keep_private': keepPrivate,
      });
      state = const PropheticSeedPrayerState(status: PropheticSeedPrayerStatus.submitted);
      return true;
    } on Object catch (e) {
      state = PropheticSeedPrayerState(
        status: PropheticSeedPrayerStatus.error,
        errorMessage: "Couldn't submit your prayer: $e",
      );
      return false;
    }
  }

  void reset() => state = const PropheticSeedPrayerState();
}

final propheticSeedPrayerControllerProvider =
    NotifierProvider<PropheticSeedPrayerController, PropheticSeedPrayerState>(
      PropheticSeedPrayerController.new,
    );
