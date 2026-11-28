import '../state/giving_form_state.dart';

/// The CTA-friendly suffix for a [GivingFrequency] — "Give N$100" (one-time,
/// no suffix) vs "Give N$100 Weekly"/"Give N$100 Monthly".
String givingFrequencyCtaSuffix(GivingFrequency frequency) => switch (frequency) {
  GivingFrequency.oneTime => '',
  GivingFrequency.weekly => ' Weekly',
  GivingFrequency.monthly => ' Monthly',
};
