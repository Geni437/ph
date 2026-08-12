import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/prayer_requests/data/repositories/prayer_requests_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_requests/presentation/providers/my_prayer_requests_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_prayer_requests_repository.dart';

void main() {
  testWidgets('resolves to AsyncData with the repository requests', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        prayerRequestsRepositoryProvider.overrideWithValue(
          FakePrayerRequestsRepository(),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );

    final state = await settled(tester, container, myPrayerRequestsProvider);

    expect(state.value, [testPrayerRequest]);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        prayerRequestsRepositoryProvider.overrideWithValue(
          FakePrayerRequestsRepository(
            failureToReturn: const Failure.unexpected(),
          ),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );

    final state = await settled(tester, container, myPrayerRequestsProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<UnexpectedFailure>());
  });
}
