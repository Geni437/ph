import 'package:freezed_annotation/freezed_annotation.dart';

part 'giving_purchase_state.freezed.dart';

enum GivingPurchaseStatus {
  idle,
  purchasing,
  verifying,
  success,
  error,
  canceled,
}

@freezed
sealed class GivingPurchaseState with _$GivingPurchaseState {
  const factory GivingPurchaseState({
    @Default(GivingPurchaseStatus.idle) GivingPurchaseStatus status,
    String? errorMessage,
  }) = _GivingPurchaseState;
}
