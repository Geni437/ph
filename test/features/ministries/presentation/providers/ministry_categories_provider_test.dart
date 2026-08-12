import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:kingdom_platform/features/ministries/presentation/providers/ministry_categories_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_ministries_repository.dart';

void main() {
  testWidgets('resolves to AsyncData with the repository categories', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        ministriesRepositoryProvider.overrideWithValue(
          FakeMinistriesRepository(),
        ),
      ],
    );

    final state = await settled(tester, container, ministryCategoriesProvider);

    expect(state.value, [testMinistryCategory]);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        ministriesRepositoryProvider.overrideWithValue(
          FakeMinistriesRepository(failureToReturn: const Failure.unexpected()),
        ),
      ],
    );

    final state = await settled(tester, container, ministryCategoriesProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<UnexpectedFailure>());
  });
}
