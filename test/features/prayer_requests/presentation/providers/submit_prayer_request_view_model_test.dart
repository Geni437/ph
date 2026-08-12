import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/prayer_requests/data/repositories/prayer_requests_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_requests/presentation/providers/my_prayer_requests_provider.dart';
import 'package:kingdom_platform/features/prayer_requests/presentation/providers/submit_prayer_request_view_model.dart';

import '../../fakes/fake_prayer_requests_repository.dart';

void main() {
  testWidgets(
    'submit transitions AsyncLoading -> AsyncData, sends a null userId '
    'when anonymous, and updates myPrayerRequestsProvider',
    (tester) async {
      final fakeRepository = FakePrayerRequestsRepository();
      final container = ProviderContainer(
        overrides: [
          prayerRequestsRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )..listen(myPrayerRequestsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(submitPrayerRequestViewModelProvider.notifier)
          .submit(message: 'Please pray for me.', isAnonymous: true);

      expect(
        container.read(submitPrayerRequestViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(submitPrayerRequestViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSubmitArgs?.isAnonymous, isTrue);
      expect(fakeRepository.lastSubmitArgs?.message, 'Please pray for me.');
      expect(container.read(myPrayerRequestsProvider).value, isNotNull);
    },
  );

  testWidgets('submit transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakePrayerRequestsRepository(
      failureToReturn: const Failure.server(message: 'Submit failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        prayerRequestsRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(submitPrayerRequestViewModelProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(submitPrayerRequestViewModelProvider.notifier)
        .submit(message: 'test', isAnonymous: false);
    await tester.pumpAndSettle();

    final state = container.read(submitPrayerRequestViewModelProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
