import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_repository_impl.dart';
import 'package:kingdom_platform/features/giving/presentation/providers/funds_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_giving_repository.dart';

void main() {
  testWidgets('resolves to AsyncData with the repository funds', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        givingRepositoryProvider.overrideWithValue(FakeGivingRepository()),
      ],
    );

    final state = await settled(tester, container, fundsProvider);

    expect(state.value, [testFund, testFund2]);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        givingRepositoryProvider.overrideWithValue(
          FakeGivingRepository(failureToReturn: const Failure.unexpected()),
        ),
      ],
    );

    final state = await settled(tester, container, fundsProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<UnexpectedFailure>());
  });
}
