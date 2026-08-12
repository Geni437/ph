import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/presentation/providers/announcements_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_church_hub_repository.dart';

void main() {
  testWidgets(
    "resolves to the repository's announcement list on success",
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          churchHubRepositoryProvider.overrideWithValue(
            FakeChurchHubRepository(),
          ),
        ],
      );

      final state = await settled(tester, container, announcementsProvider);

      expect(state.value, [testAnnouncement]);
    },
  );

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        churchHubRepositoryProvider.overrideWithValue(
          FakeChurchHubRepository(
            failureToReturn: const Failure.network(),
          ),
        ),
      ],
    );

    final state = await settled(tester, container, announcementsProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<NetworkFailure>());
  });
}
