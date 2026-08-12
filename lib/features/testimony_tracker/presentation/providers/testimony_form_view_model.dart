import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/testimony_tracker_repository_impl.dart';
import 'my_testimonies_provider.dart';

part 'testimony_form_view_model.g.dart';

/// Backs both the create and edit forms — one view model, since the
/// fields are identical either way. A one-shot, non-family provider,
/// the same reasoning `DreamEntryFormViewModel` used.
@riverpod
class TestimonyFormViewModel extends _$TestimonyFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Only whether [id] is passed decides which repository method runs.
  /// Editing an already-approved testimony un-approves it server-side
  /// — see `TestimonyTrackerRepository.updateTestimony`.
  Future<void> save({
    required String description,
    required bool isPublic,
    String? id,
    String? title,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(testimonyTrackerRepositoryProvider);
    final result = id == null
        ? await repository.createTestimony(
            userId: ref.read(currentUserIdProvider),
            title: title,
            description: description,
            isPublic: isPublic,
          )
        : await repository.updateTestimony(
            id: id,
            title: title,
            description: description,
            isPublic: isPublic,
          );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(myTestimoniesProvider);
  }
}
