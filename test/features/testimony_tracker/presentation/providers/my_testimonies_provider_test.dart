import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/testimony_tracker/data/repositories/testimony_tracker_repository_impl.dart';
import 'package:kingdom_platform/features/testimony_tracker/presentation/providers/my_testimonies_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_testimony_tracker_repository.dart';

void main() {
  testWidgets('resolves to AsyncData with the repository testimonies', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        testimonyTrackerRepositoryProvider.overrideWithValue(
          FakeTestimonyTrackerRepository(),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );

    final state = await settled(tester, container, myTestimoniesProvider);

    expect(state.value, [testTestimony]);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        testimonyTrackerRepositoryProvider.overrideWithValue(
          FakeTestimonyTrackerRepository(
            failureToReturn: const Failure.unexpected(),
          ),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );

    final state = await settled(tester, container, myTestimoniesProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<UnexpectedFailure>());
  });
}
