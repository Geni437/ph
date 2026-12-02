import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A gift Google Play has charged that our server hasn't recorded yet.
class UnconfirmedGift {
  const UnconfirmedGift({
    required this.productId,
    required this.purchaseToken,
    required this.fundId,
    required this.isSubscription,
  });

  factory UnconfirmedGift.fromJson(Map<String, dynamic> json) =>
      UnconfirmedGift(
        productId: json['productId'] as String,
        purchaseToken: json['purchaseToken'] as String,
        fundId: json['fundId'] as String,
        isSubscription: json['isSubscription'] as bool,
      );

  final String productId;
  final String purchaseToken;
  final String fundId;
  final bool isSubscription;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'purchaseToken': purchaseToken,
    'fundId': fundId,
    'isSubscription': isSubscription,
  };
}

/// Remembers charged-but-unconfirmed gifts on the device until the server
/// records them. A one-time gift is consumed on the phone as soon as Google
/// charges it, so Google never hands it back again: this list is the only
/// way to retry its confirmation after a failure (no network, expired
/// sign-in, app closed mid-way).
class UnconfirmedGiftStore {
  const UnconfirmedGiftStore();

  static const String _key = 'giving.unconfirmed_gifts';

  Future<List<UnconfirmedGift>> all() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      return [
        for (final Object? item in jsonDecode(raw) as List<Object?>)
          UnconfirmedGift.fromJson(item! as Map<String, dynamic>),
      ];
    } on Object {
      return [];
    }
  }

  Future<void> add(UnconfirmedGift gift) async {
    final List<UnconfirmedGift> gifts = await all();
    gifts
      ..removeWhere((g) => g.purchaseToken == gift.purchaseToken)
      ..add(gift);
    await _save(gifts);
  }

  Future<void> remove(String purchaseToken) async {
    final List<UnconfirmedGift> gifts = await all();
    gifts.removeWhere((g) => g.purchaseToken == purchaseToken);
    await _save(gifts);
  }

  Future<void> _save(List<UnconfirmedGift> gifts) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode([for (final g in gifts) g.toJson()]),
    );
  }
}
