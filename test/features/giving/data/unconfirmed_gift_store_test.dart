import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/giving/data/unconfirmed_gift_store.dart';
import 'package:kingdom_platform/features/giving/domain/entities/giving_frequency.dart';
import 'package:kingdom_platform/features/giving/domain/giving_product_catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const store = UnconfirmedGiftStore();
  const monthly = UnconfirmedGift(
    productId: 'gift_monthly_500',
    purchaseToken: 'token-a',
    fundId: 'fund-1',
    isSubscription: true,
  );
  const oneTime = UnconfirmedGift(
    productId: 'gift_one_time_1000',
    purchaseToken: 'token-b',
    fundId: 'fund-2',
    isSubscription: false,
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('keeps a charged gift until it is removed', () async {
    await store.add(monthly);
    await store.add(oneTime);

    final List<UnconfirmedGift> saved = await store.all();
    expect(saved.map((g) => g.purchaseToken), ['token-a', 'token-b']);
    expect(saved.first.fundId, 'fund-1');
    expect(saved.first.isSubscription, isTrue);

    await store.remove('token-a');
    expect((await store.all()).map((g) => g.purchaseToken), ['token-b']);
  });

  test('the same purchase is stored once', () async {
    await store.add(monthly);
    await store.add(monthly);
    expect(await store.all(), hasLength(1));
  });

  test('unreadable saved data is treated as empty', () async {
    SharedPreferences.setMockInitialValues({
      'giving.unconfirmed_gifts': 'not json',
    });
    expect(await store.all(), isEmpty);
  });

  test('product ids map back to their frequency', () {
    expect(
      GivingProductCatalog.frequencyOf('gift_monthly_500'),
      GivingFrequency.monthly,
    );
    expect(
      GivingProductCatalog.frequencyOf('gift_one_time_10000'),
      GivingFrequency.oneTime,
    );
    expect(
      GivingProductCatalog.frequencyOf('gift_weekly_2000'),
      GivingFrequency.weekly,
    );
    expect(GivingProductCatalog.frequencyOf('gift_monthly_123'), isNull);
    expect(GivingProductCatalog.frequencyOf('something_else'), isNull);
  });
}
