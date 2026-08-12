import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../state/giving_form_state.dart';

part 'giving_form_provider.g.dart';

/// The in-progress gift being composed on `GivingScreen` — fund, amount,
/// and frequency selection. Reset after a successful gift so the screen
/// starts fresh rather than showing a stale amount.
@riverpod
class GivingForm extends _$GivingForm {
  @override
  GivingFormState build() => const GivingFormState();

  void setFund(String fundId) => state = state.copyWith(fundId: fundId);

  void setAmountCents(int amountCents) =>
      state = state.copyWith(amountCents: amountCents);

  void setFrequency(GivingFrequency frequency) =>
      state = state.copyWith(frequency: frequency);

  void reset() => state = const GivingFormState();
}
