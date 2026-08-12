/// Hand-rolled, same convention as `live_church`'s `sermon_formatting.dart`
/// — this codebase doesn't depend on `intl`.
String formatAmountCents(int amountCents, {String currency = 'usd'}) {
  final double amount = amountCents / 100;
  return '${_currencySymbol(currency)}${amount.toStringAsFixed(2)}';
}

String _currencySymbol(String currency) => switch (currency.toLowerCase()) {
  'usd' => r'$',
  'eur' => '€',
  'gbp' => '£',
  _ => '${currency.toUpperCase()} ',
};
