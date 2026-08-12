import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/categories_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_live_church_repository.dart';

void main() {
  testWidgets('resolves to AsyncData with the repository categories', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        liveChurchRepositoryProvider.overrideWithValue(
          FakeLiveChurchRepository(),
        ),
      ],
    );

    final state = await settled(tester, container, categoriesProvider);

    expect(state.value, [testCategory]);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        liveChurchRepositoryProvider.overrideWithValue(
          FakeLiveChurchRepository(
            failureToReturn: const Failure.unexpected(),
          ),
        ),
      ],
    );

    final state = await settled(tester, container, categoriesProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<UnexpectedFailure>());
  });
}
