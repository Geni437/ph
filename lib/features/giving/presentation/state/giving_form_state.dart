import 'package:freezed_annotation/freezed_annotation.dart';

part 'giving_form_state.freezed.dart';

enum GivingFrequency { oneTime, weekly, monthly }

@freezed
sealed class GivingFormState with _$GivingFormState {
  const factory GivingFormState({
    String? fundId,
    @Default(0) int amountCents,
    @Default(GivingFrequency.oneTime) GivingFrequency frequency,
  }) = _GivingFormState;
}

extension GivingFormStateX on GivingFormState {
  bool get canSubmit => fundId != null && amountCents > 0;
}
