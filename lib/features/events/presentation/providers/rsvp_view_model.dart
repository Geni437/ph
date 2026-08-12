import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/events_repository_impl.dart';
import '../../domain/entities/event_rsvp.dart';
import 'my_rsvp_provider.dart';
import 'my_upcoming_events_provider.dart';

part 'rsvp_view_model.g.dart';

/// Family-keyed by `eventId` — a list of event cards must let one card's
/// RSVP button show a loading state without freezing every other card's
/// button too, the same reasoning `RecurringGiftCancelViewModel` used in
/// Phase 4.
@riverpod
class RsvpViewModel extends _$RsvpViewModel {
  @override
  AsyncValue<void> build(String eventId) => const AsyncData(null);

  Future<void> setRsvp({
    required RsvpStatus status,
    required int guestCount,
  }) async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(eventsRepositoryProvider);
    final result = await repository.setRsvp(
      userId: userId,
      eventId: eventId,
      status: status,
      guestCount: guestCount,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(myRsvpProvider(eventId))
        ..invalidate(myUpcomingEventsProvider);
    }
  }
}
