import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_repository_impl.dart';
import 'package:kingdom_platform/features/giving/presentation/providers/gift_history_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_giving_repository.dart';

void main() {
  testWidgets('resolves to AsyncData with the repository gift history', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        givingRepositoryProvider.overrideWithValue(FakeGivingRepository()),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );

    final state = await settled(tester, container, giftHistoryProvider);

    expect(state.value, [testGift]);
  });
}
