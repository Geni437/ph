import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/events_repository_impl.dart';
import '../../domain/entities/event_rsvp.dart';

part 'my_rsvp_provider.g.dart';

/// The signed-in user's own RSVP for one event — null if they haven't
/// responded yet. Family-keyed by `eventId` since a screen may show
/// several events' RSVP state independently (e.g. a list of event cards).
@riverpod
Future<EventRsvp?> myRsvp(Ref ref, String eventId) async {
  final userId = ref.watch(currentUserIdProvider);
  final repository = ref.watch(eventsRepositoryProvider);
  final result = await repository.getMyRsvp(userId: userId, eventId: eventId);
  return result.fold((failure) => throw failure, (data) => data);
}
