import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../events/data/repositories/events_repository_impl.dart';
import 'admin_events_provider.dart';

part 'event_delete_view_model.g.dart';

/// Family-keyed by event id, so one row's delete can show a loading state
/// without freezing every other row's delete button too.
@riverpod
class EventDeleteViewModel extends _$EventDeleteViewModel {
  @override
  AsyncValue<void> build(String eventId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(eventsRepositoryProvider);
    final result = await repository.deleteEvent(eventId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminEventsProvider);
  }
}
