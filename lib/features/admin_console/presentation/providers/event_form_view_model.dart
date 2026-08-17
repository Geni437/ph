import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../events/data/repositories/events_repository_impl.dart';
import 'admin_events_provider.dart';

part 'event_form_view_model.g.dart';

/// Backs both creating a new event and editing an existing one. Only
/// whether an id is passed to `save` decides which repository method
/// runs — the same shape `SermonFormViewModel` established.
@riverpod
class EventFormViewModel extends _$EventFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> save({required Map<String, dynamic> data, String? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(eventsRepositoryProvider);
    final result = id == null
        ? await repository.createEvent(data)
        : await repository.updateEvent(id, data);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminEventsProvider);
  }
}
